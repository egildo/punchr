# Volume icons (2026-10-29)

`punchr volume`, built on the finding of `notes/2026-10-25-sidebar.md` (a `.VolumeIcon.icns` plus the
custom-icon bit works on the desktop and in windows, not in the sidebar). macOS 26.6.2. All tests on
8–20 MB APFS disk images made in the session's scratchpad, mounted with `-nobrowse`, ejected and deleted.

## Measured

- The system's drive pictures are in `/System/Library/Extensions/IOStorageFamily.kext/Contents/Resources`:
  `External.icns` (orange), `Internal.icns` (grey with the Apple), `Removable.icns` (white, a down arrow).
- A disk image reports `Removable` to DiskArbitration, so it gets the `Removable` picture. The choice is:
  removable media, then other non-internal devices (`External`), else `Internal`.
- The icon file is 95 KB at two sizes (128 and 512 px); the system's icons carry fine detail.
- Writing into a volume's root makes macOS add its own `com.apple.provenance` attribute to the root. It stays
  after `--clear`; it is not punchr's, so the check leaves it out.
- Idempotency holds: the same call twice draws byte-identical files, so the second plan is empty.

## Seen by eye

A rendered sheet of the three drives with the badge, on light and dark backgrounds, at 240, 64 and 32 px
(the symbol `externaldrive.connected.to.line.below`). Not yet seen in a live Finder window or on the desktop
this round: the scratch images were mounted out of sight.

## Not done

- Nothing on a real volume, by rule.
- The badge's position and size were tuned by eye on the sheet only.
