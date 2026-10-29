# punchr

**Dresses folders in Finder by the state another program names.**

Tabularium, or anything else, says a folder is *ahead*; a **punch** says what *ahead* looks like. punchr knows nothing about git or tabularium. One punch, two renderers: **badges**, drawn live by a Finder Sync extension, for looks that follow a state (ahead, behind, dirty, syncing), with nothing written to disk; and **written looks** (tags, stamps, custom icons, Finder comments) stored on the folder itself. Tags, stamps and icons are for looks that do not move; a comment may follow a state, because records such as tabularium's leave it out.

Named for type founding: a letter's punch is cut once in steel and struck into every matrix that casts it, as a punch here is written once and struck onto every folder that wears its looks.

## Status

Written looks work: `read`, `strike` and `clear`, checked on scratch folders and by eye in Finder; comments joined them in 0.2.0, files in 0.3.0. Shelves work too: sidebar rows of links, each with its own SF Symbol. So do volume icons: the system's drive icon with an SF Symbol badge, on the desktop and in Finder windows (not in the sidebar, which always draws a plain outline). Badges do not yet: the extension still draws one test badge on any folder named `lean-a` under your home, and the feed file that will drive it is not written. The first feature's spec, plan and tasks are in [specs/001-punch-and-strike](specs/001-punch-and-strike/spec.md); comments and `--live` are in [specs/002-live-comments](specs/002-live-comments/spec.md), files in [specs/003-files-wear-tags](specs/003-files-wear-tags/spec.md), shelves in [specs/004-shelves](specs/004-shelves/spec.md), volume icons in [specs/005-volume-icons](specs/005-volume-icons/spec.md); what was measured is in the dated notes under [notes/](notes/).

## The punch

A punch is a JSON5 file (JSON with comments, bare keys, single quotes and trailing commas), kept in `~/.config/punchr/` and named by its file name. It says what it owns and what each look puts there:

```json5
// ~/.config/punchr/client.json5
{
  owns: { tags: ['client'], stamp: true, icon: true },
  looks: {
    zente: { tags: [{ client: 'grey' }], icon: 'logos/zente.svg' },
    acme:  { tags: [{ client: 'grey' }], stamp: { emoji: 'ACME' } },
  },
}
```

Tag colours are Finder's seven, or `none`: grey, green, purple, blue, yellow, red, orange. A stamp is an SF Symbol (`{ sym: 'arrow.triangle.branch' }`), or an emoji or short word (`{ emoji: '🦊' }`); icon fonts do not work. An icon is a PNG, JPEG or SVG, relative to the punch file. A punch touches only what it owns: other tags, attributes and stamps stay as they are.

A punch may also own the Finder comment, the text in Get Info and in a list view's Comments column, and a look may set it to fixed text:

```json5
// ~/.config/punchr/state.json5
{
  owns: { comment: true },
  looks: { ahead: { comment: 'AHEAD' }, behind: { comment: 'BEHIND' } }, // clear removes it
}
```

A punch that owns the comment owns it whole: a comment written by hand is replaced, and the plan marks it `(not this punch's)`. punchr sets the comment through Finder itself, so Finder shows it at once; Finder also keeps a copy in the parent folder's `.DS_Store`. The first time, macOS asks for permission to control Finder. If that is refused, each folder fails with a message pointing to System Settings → Privacy & Security → Automation, where it can be allowed later.

```
punchr read <item>... [--punch <punch>]...                  what each folder or file wears, and which look it matches
punchr strike <punch> <look> <item>... [--force] [--live]   dress the folders and files in a look
punchr clear <punch> <item>... [--force] [--live]           remove what the punch owns
```

Files wear looks too: a regular file can wear tags (Finder shows the colour's dot) and a comment. A stamp and an icon are for folders only, so a look holding either, struck on a file, fails for that file with `a file wears no stamp or icon` and writes nothing to it. A Finder alias is a file and wears the tags itself; symbolic links are never followed.

`--live` is a promise from the caller that the look follows a state: punchr then refuses, with status 2, a punch that owns tags, a stamp or an icon, so a moving state can only reach a comment.

`strike` and `clear` show their plan first. At a terminal they ask before writing; `--force` writes without asking; in a pipe or with `--json` they stop at the plan. A punch is a name in `~/.config/punchr/` or a path. A folder wears one look of each punch at a time. Folders on one volume struck together share one icon file of about 20 KB, through hard links.

A custom icon is a hidden `Icon\r` file inside the folder. In a git repository it shows up as untracked; add `Icon?` to your global gitignore.

## Shelves

A **shelf** is a row in Finder's sidebar, beside iCloud Drive and OneDrive, with its own name and SF Symbol, holding Finder aliases of folders and files that stay where they are. A punch declares shelves; nothing is written on the items a shelf links to.

```json5
// ~/.config/punchr/client.json5
{
  shelves: {
    clients: { name: 'Clients', symbol: 'person.2' }, // the key, clients, is never renamed
  },
}
```

```
punchr shelve <punch> <shelf> <item>... [--force]     put folders and files on a shelf; sets the shelf up the first time
punchr unshelve <punch> <shelf> <item>... [--force]   take them off
punchr shelves [--refresh | --tidy] [--force]         list every shelf and its links
```

Like `strike`, both show a plan and ask first. The first time a shelf is set up, Finder shows a banner inside its row: click **Enable** once. After that, changes appear in an open Finder window within a second, and a file dropped onto a shelf bounces back. An alias follows its folder when the folder is moved or renamed; `punchr shelves` marks a link whose target is gone as `missing`. Pick symbol names from Apple's SF Symbols app; punchr cannot check them.

Each shelf is a small app that punchr makes from a template inside Punchr.app and keeps in `~/Library/Application Support/punchr/Shelves/`: macOS takes a sidebar row's symbol from an app's extension, so one symbol per row means one app per shelf. After `brew upgrade punchr`, run `punchr shelves --refresh` to rebuild them; they stay enabled. `punchr shelves --tidy` removes the shelves no punch declares any more. macOS keeps an empty 32 KB folder per removed shelf in `~/Library/Containers/local.punchr.shelf.*`, which Finder can move to the Bin.

## Volume icons

A volume can wear the system's own drive icon with an SF Symbol drawn as a small badge at the lower right, as Finder draws its own badges. The drive is read from macOS at the moment of the call (`External`, `Internal` or `Removable`, whichever fits the volume), so it follows the system's style.

```
punchr volume <mount point> --badge <SF Symbol> [--force] [--json]   badge the volume's icon
punchr volume <mount point> --clear [--force] [--json]               take it off
```

The path must be a volume's mount point, such as `/Volumes/Projects`. Like `strike`, it shows the plan and asks first at a terminal; `--force` writes, and with `--json` or in a pipe it stops at the plan. `--json` answers `{ "path": …, "changes": [ "+ badge externaldrive" ], "error": … }`: `changes` is empty when the volume already wears exactly that icon, and `error` appears only on failure (exit status 1). A bad call prints the usage and exits 2.

The icon is a hidden `.VolumeIcon.icns` at the volume's root, about 90 KB, with the custom-icon bit set in the root's Finder information. It shows on the desktop and in Finder windows, not in the sidebar. `--clear` removes only an icon punchr wrote; another `.VolumeIcon.icns` stays, and `--badge` over one says `− icon (not punchr's)` in its plan. After an OS update that changes the drive pictures, the next call finds a difference and rewrites the icon once.

## Build

Needs macOS 26 (Tahoe) and the Command Line Tools; no Xcode, no developer account.

```sh
./build.sh            # builds build/Punchr.app, ad-hoc signed, the extensions sandboxed, the shelf template inside; build/punchr is the command
./build.sh check      # also runs the checks, in a temporary folder
./build.sh register   # also registers it with Launch Services and PlugInKit
```

The extension is needed only for badges. To try it, enable it (System Settings → General → Login Items & Extensions, or `pluginkit -e use -i local.punchr.findersync`) and restart Finder (`killall Finder`): Finder loads extensions only when it starts.

`experiments/lean-icon.ts` writes a hand-made 5 KB folder icon and hard-links it into several folders (Deno).

## Licence

MIT.
