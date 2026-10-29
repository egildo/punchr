// A volume's icon: the system's own drive icon with an SF Symbol drawn as a badge at the lower right, written as a
// hidden .VolumeIcon.icns at the volume's root plus the custom-icon bit (notes/2026-10-25-sidebar.md).
import Cocoa
import DiskArbitration

enum VolumeAttr { static let badge = "local.punchr.volume-badge" } // on the icon file: the symbol, and that punchr wrote it

func volumeIconFile(_ mount: String) -> String { (mount as NSString).appendingPathComponent(".VolumeIcon.icns") }

// The path's mount point is itself (mount-points-only); nil when it is not one.
func mountDevice(_ path: String) -> String? {
  var fs = statfs()
  guard let real = realpath(path, nil) else { return nil }
  defer { free(real) }
  guard statfs(real, &fs) == 0 else { return nil }
  let on = withUnsafeBytes(of: &fs.f_mntonname) { String(cString: $0.bindMemory(to: CChar.self).baseAddress!) }
  guard on == String(cString: real) else { return nil }
  return withUnsafeBytes(of: &fs.f_mntfromname) { String(cString: $0.bindMemory(to: CChar.self).baseAddress!) }
}

// The system's drive icon that fits the volume: removable media, other external drives, internal drives
// (the-systems-own-drive). Read from the system at every call, never copied.
func baseIcon(device: String) -> URL {
  var name = "External"
  if let session = DASessionCreate(nil), let disk = DADiskCreateFromBSDName(nil, session, device),
     let d = DADiskCopyDescription(disk) as? [String: Any] {
    if d[kDADiskDescriptionMediaRemovableKey as String] as? Bool == true { name = "Removable" }
    else if d[kDADiskDescriptionDeviceInternalKey as String] as? Bool == true { name = "Internal" }
  }
  return URL(fileURLWithPath: "/System/Library/Extensions/IOStorageFamily.kext/Contents/Resources/\(name).icns")
}

// The drive with a soft rounded plate at the lower right, as Finder draws its own badges: a light gradient, a shadow
// below, a white highlight on the upper edge, the symbol in graphite (the-badge-is-drawn-like-finders).
func badgedDrive(_ base: NSImage, symbol: NSImage) -> NSImage {
  NSImage(size: NSSize(width: 512, height: 512), flipped: false) { rect in
    base.draw(in: rect)
    let plate = NSRect(x: 286, y: 40, width: 176, height: 176)
    let shape = NSBezierPath(roundedRect: plate, xRadius: 46, yRadius: 46)
    NSGraphicsContext.saveGraphicsState()
    let shadow = NSShadow()
    shadow.shadowColor = NSColor(white: 0, alpha: 0.5); shadow.shadowBlurRadius = 16; shadow.shadowOffset = NSSize(width: 0, height: -8)
    shadow.set()
    NSColor.white.setFill(); shape.fill()
    NSGraphicsContext.restoreGraphicsState()
    NSGradient(starting: NSColor(white: 1, alpha: 1), ending: NSColor(white: 0.86, alpha: 1))?.draw(in: shape, angle: -90)
    NSColor(white: 0, alpha: 0.16).setStroke(); shape.lineWidth = 2; shape.stroke()
    let inner = NSBezierPath(roundedRect: plate.insetBy(dx: 3, dy: 3), xRadius: 43, yRadius: 43)
    NSGraphicsContext.saveGraphicsState(); shape.addClip()
    NSGradient(colors: [NSColor(white: 1, alpha: 0.95), NSColor(white: 1, alpha: 0)], atLocations: [0, 0.35], colorSpace: .deviceRGB)?
      .draw(in: { let p = NSBezierPath(rect: plate); p.append(inner); p.windingRule = .evenOdd; return p }(), angle: -90)
    NSGraphicsContext.restoreGraphicsState()
    // The symbol, fitted inside the plate and tinted graphite.
    let room = plate.insetBy(dx: 36, dy: 36), s = symbol.size
    let k = min(room.width / s.width, room.height / s.height)
    let box = NSRect(x: room.midX - s.width * k / 2, y: room.midY - s.height * k / 2, width: s.width * k, height: s.height * k)
    let tint = NSImage(size: box.size, flipped: false) { r in
      symbol.draw(in: r); NSColor(white: 0.27, alpha: 1).set(); r.fill(using: .sourceIn); return true
    }
    tint.draw(in: box)
    return true
  }
}

func volumeSymbol(_ name: String) -> NSImage? {
  guard let s = NSImage(systemSymbolName: name, accessibilityDescription: nil) else { return nil }
  return s.withSymbolConfiguration(NSImage.SymbolConfiguration(pointSize: 120, weight: .semibold))
}

struct VolumePlan {
  let path: String
  var changes: [String] = []
  var icon: Data? // the icns to write; nil to remove
  var symbol: String?
  var error: String?
}

// `symbol` nil is --clear. Compares the file and the bit with what would be written (volume-is-idempotent).
func planVolume(_ path: String, symbol: String?) -> VolumePlan {
  var p = VolumePlan(path: path, symbol: symbol)
  guard let device = mountDevice(path) else { p.error = "\(path): not a mount point"; return p }
  let file = volumeIconFile(path)
  let there = try? Data(contentsOf: URL(fileURLWithPath: file))
  var ours: String?
  if let d = (try? getAttr(file, VolumeAttr.badge)) ?? nil { ours = String(decoding: d, as: UTF8.self) }
  var bit = false
  if let info = (try? getAttr(path, Attr.finderInfo)) ?? nil, info.count > 8 { bit = info[info.startIndex + 8] & 0x04 != 0 }

  if let symbol {
    guard let glyph = volumeSymbol(symbol) else { p.error = "\(path): no SF Symbol named \(symbol)"; return p }
    guard let base = NSImage(contentsOf: baseIcon(device: device)), let want = try? icnsData(badgedDrive(base, symbol: glyph), path) else {
      p.error = "\(path): cannot draw the icon"; return p
    }
    p.icon = want
    if there == want && ours == symbol && bit { return p }
    if there != nil { p.changes.append(ours.map { "− badge \($0)" } ?? "− icon (not punchr's)") }
    p.changes.append("+ badge \(symbol)")
  } else if let ours, there != nil {
    p.changes.append("− badge \(ours)")
  }
  return p
}

func carryOut(_ plan: VolumePlan) -> VolumePlan {
  var p = plan
  guard p.error == nil, !p.changes.isEmpty else { return p }
  let file = volumeIconFile(p.path)
  do {
    if let icon = p.icon, let symbol = p.symbol {
      if FileManager.default.fileExists(atPath: file) && unlink(file) < 0 { throw FolderError(file) }
      guard FileManager.default.createFile(atPath: file, contents: icon) else { throw FolderError(file, "cannot create the icon file") }
      try setAttr(file, VolumeAttr.badge, Data(symbol.utf8))
      try setFinderBit(p.path, 0x04, true)
    } else {
      if FileManager.default.fileExists(atPath: file) && unlink(file) < 0 { throw FolderError(file) }
      try setFinderBit(p.path, 0x04, false)
    }
  } catch { p.error = "\(error)" }
  return p
}
