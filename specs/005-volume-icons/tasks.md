---

description: "Tasks for volume icons"
---

# Tasks: Volume icons

**Input**: [spec.md](spec.md), [plan.md](plan.md)

- [x] T001 Share the icns builder and PNG helper in `Sources/core/Icon.swift`
- [x] T002 `Sources/core/Volume.swift`: mount point, base icon, drawing, plan, write (`mount-points-only`, `the-systems-own-drive`, `volume-is-idempotent`, `only-what-punchr-wrote`, `an-unknown-symbol-fails`)
- [x] T003 The verb in `Sources/app/main.swift`, usage line, `-framework DiskArbitration` in `build.sh` (`plan-first`)
- [x] T004 Checks on a scratch disk image (`badge-then-clear-restores`)
- [x] T005 By eye on a scratch image; `notes/2026-10-29-volume-icons.md` (`volume-icon-seen`)
- [x] T006 README, version 0.5.0 after the merge; gate; merge `volume-icons-round` with `--no-ff`
