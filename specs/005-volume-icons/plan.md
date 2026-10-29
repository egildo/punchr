# Implementation Plan: Volume icons

**Branch**: `volume-icons-round` | **Date**: 2026-10-29 | **Spec**: [spec.md](spec.md)

## Summary

One new file, `Sources/core/Volume.swift`: mount-point test (`statfs`), base icon choice
(DiskArbitration: removable media gets `Removable`, other non-internal gets `External`, else
`Internal`), drawing (the system's icns plus a plate and the symbol, in an `NSImage` drawing
handler), the plan, and the write. `Icon.swift` gives up its icns builder (`icnsData`) and PNG
helper so the folder icon and the volume icon share them. `main.swift` gets the verb.

## Decisions

- **Two sizes, 128 and 512 px** (`ic07`, `ic09`), as the folder icon: Lean.
- **Plan compares bytes.** The icon is drawn each call and compared with the file; drawing is
  deterministic for one OS. An OS update that changes the system icon shows as a change once.
- **A marker attribute** names punchr's file and the symbol, so `--clear` can say `− badge <symbol>`
  and leave a foreign icon alone.
- **Exit codes**: 2 for a bad call (the usage line), 1 for a refused or failed volume.

## Constitution Check

| Principle | Check |
|---|---|
| Blind to its callers | Pass: takes a path and a symbol; knows nothing of Tabularius. |
| Moving state stays live | Pass: the verb is for icons that do not move; the caller keeps the icon, not a state. |
| Touch only what the punch owns | Pass: plan first; only the file punchr wrote is removed; the bit alone. |
| Finder's own doors | Pass: `.VolumeIcon.icns` and the Finder-information bit, measured in `notes/2026-10-25-sidebar.md`; the system's icon read, not copied into the source. |
| Lean | Pass: two sizes, shared builder, no new dependency (DiskArbitration is a system framework). |

## Complexity Tracking

None.
