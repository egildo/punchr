# Feature Specification: Volume icons

**Feature Branch**: `volume-icons-round`

**Created**: 2026-10-29

**Status**: Built

**Input**: Description from the Tabularius session: "Tabularius keeps a controlled volume's icon
by calling a punchr verb: the system's drive icon with an SF Symbol as a badge."

## User Scenarios & Testing *(mandatory)*

A volume wears a custom icon from a hidden `.VolumeIcon.icns` at its root and the custom-icon
bit in the root's Finder information (measured in `notes/2026-10-25-sidebar.md`: shown on the
desktop and in Finder windows, not in the sidebar, which always draws a plain outline).

### User Story 1 - Badge a volume (Priority: P1)

**Acceptance Scenarios**:

1. **Given** a mounted volume, **When** `punchr volume <mount point> --badge <symbol> --force`
   runs, **Then** the volume wears the system's own drive icon with the symbol drawn as a small
   badge at the lower right, on the desktop and in Finder windows.
2. **Given** a volume already wearing exactly that icon, **When** the same call runs, **Then**
   the plan has no changes and nothing is written.
3. **Given** a volume wearing a badge, **When** it is called with another symbol, **Then** the
   old badge is removed and the new one written.
4. **Given** a badged volume, **When** `--clear` runs, **Then** the icon file and the bit go.

### User Story 2 - Called by another program (Priority: P1)

`--json` answers one object, so a caller can tell *holds* from *changed* from *failed*.

## Requirements *(mandatory)*

- **`mount-points-only`**: `<path>` MUST be a volume's mount point; anything else is refused with
  `<path>: not a mount point`, writing nothing.
- **`the-systems-own-drive`**: the base picture MUST be read at strike time from
  `IOStorageFamily.kext/Contents/Resources` (`External.icns`, `Internal.icns`, `Removable.icns`,
  chosen to match the volume), never bundled.
- **`the-badge-is-drawn-like-finders`**: a soft rounded plate with a subtle shadow and highlight,
  the symbol in it, at the lower right.
- **`plan-first`**: as `strike`: the plan shows first; at a terminal punchr asks `[y/N]`;
  `--force` writes; with `--json` or in a pipe it stops at the plan.
- **`volume-is-idempotent`**: what is there is compared with what would be written (file bytes,
  the bit); equal means no changes.
- **`only-what-punchr-wrote`**: the icon file carries the attribute `local.punchr.volume-badge`
  with the symbol's name. `--clear` removes only a file that has it; another `.VolumeIcon.icns`
  stays. `--badge` over another's file replaces it, and the plan says so
  (`− icon (not punchr's)`). The custom-icon bit is set and cleared alone (`set-only-the-icon-bit`).
- **`an-unknown-symbol-fails`**: a name the system has no SF Symbol for fails, writing nothing.

## The call

```
punchr volume <path> --badge <SF Symbol name> [--force] [--json]
punchr volume <path> --clear [--force] [--json]
```

`--json` answers one object, exit 0, or 1 with `error` present:

```json
{ "path": "/Volumes/Projects", "changes": ["+ badge externaldrive.connected.to.line.below"] }
```

`changes` is empty when nothing is to change. A removal reads `− badge <symbol>`. A missing,
both or unknown option exits 2 with the usage line, as the other verbs do.

## Success Criteria

- **`badge-then-clear-restores`**: a volume badged and cleared has every attribute of its root as before.
- **`volume-icon-seen`**: the badged icon, seen on a scratch image (desktop or window), is the
  system's drive with the badge at the lower right.
