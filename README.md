<p align="center"><img src="docs/logo.svg" alt="punchr" width="360"></p>

**Your folders, dressed for the state they are in.**

A **punch** is a small JSON5 file that names some looks. This one dresses client folders:

```json5
// ~/.config/punchr/client.json5
{
  owns: { tags: ['client'], stamp: true },
  looks: {
    acme:  { tags: [{ client: 'grey' }], stamp: { emoji: 'ACME' } },
    zente: { tags: [{ client: 'grey' }], stamp: { sym: 'leaf' } },
  },
}
```

Strike a look onto a folder, and punchr shows what it is about to change before it writes anything:

```
$ punchr strike client acme ~/Clients/Acme
· /Users/you/Clients/Acme
    + tag client (grey)
    + stamp emoji ACME
Strike? [y/N]
```

Say yes, and the folder wears a grey tag and the word ACME stamped on its icon. The files in it are never touched.

## The problem

Open a folder of forty projects in Finder and you see forty identical blue folders. Three are ahead of their remote. One has work nobody has committed. Two belong to a client who left last year. Finder can't tell you which, so you open them one by one.

punchr lets a folder show what it is. It can give a folder a colour tag, a small stamp on its icon, an icon of its own or a line in the Comments column, according to what some other program says about it. punchr never decides a folder is *ahead*: tabularium does, or a script, or you. punchr knows only what *ahead* should look like, and puts that look on every folder that is.

## Install

```sh
brew install egildo/apps/punchr
```

The formula builds punchr from source with your own Command Line Tools, so there is nothing to trust beyond the code in this repository. punchr needs macOS 26 (Tahoe). To build it yourself, see [Working on it](#working-on-it).

## Quick start

1. Make the folder `~/.config/punchr/`, and save the punch above in it as `client.json5`.
2. Strike the look: `punchr strike client acme ~/Clients/Acme`. punchr shows the plan and asks.
3. See what the folder wears: `punchr read ~/Clients/Acme`.
4. Take the look off again: `punchr clear client ~/Clients/Acme`.

## Punches and looks

A punch is a JSON5 file, which is JSON that also allows comments, bare keys, single quotes and trailing commas. Punches live in `~/.config/punchr/` and are called by their file name, or you can pass a path. Each punch says two things: what it **owns** and what each **look** puts there.

A look can give a folder:

- **Tags.** Finder's seven colours (grey, green, purple, blue, yellow, red, orange) or `none`.
- **A stamp.** An SF Symbol (`{ sym: 'arrow.triangle.branch' }`), or an emoji or short word (`{ emoji: '🦊' }`), drawn onto the folder's icon. Icon fonts don't work.
- **An icon.** A PNG, JPEG or SVG (`icon: 'logos/zente.svg'`), with a path relative to the punch file.
- **A comment.** Fixed text that shows in Get Info and in a list view's Comments column.

Tags, stamps and icons are for looks that stay put, like "this is a client folder". A comment can follow a state that moves, like "ahead", because records such as tabularium's ignore it:

```json5
// ~/.config/punchr/state.json5
{
  owns: { comment: true },
  looks: { ahead: { comment: 'AHEAD' }, behind: { comment: 'BEHIND' } }, // clear removes it
}
```

### The commands

```
punchr read <item>... [--punch <punch>]...                  what each folder or file wears, and which look it matches
punchr strike <punch> <look> <item>... [--force] [--live]   dress the folders and files in a look
punchr clear <punch> <item>... [--force] [--live]           remove what the punch owns
```

### What punchr promises

- **It touches only what the punch owns.** Your other tags, attributes and stamps stay as they are.
- **It shows the plan first.** At a terminal, `strike` and `clear` ask before writing. `--force` writes without asking. In a pipe or with `--json`, they stop at the plan.
- **One look per punch.** A folder wears one look of each punch at a time.
- **`--live` is a promise from the caller** that the look follows a changing state. punchr then refuses, with exit status 2, any punch that owns tags, a stamp or an icon, so a moving state can only reach a comment.

### Good to know

- **A comment is owned whole.** A punch that owns the comment replaces one you wrote by hand, and the plan marks it `(not this punch's)`. punchr sets the comment through Finder itself, so it shows at once. Finder also keeps a copy in the parent folder's `.DS_Store`.
- **The first comment needs a permission.** macOS asks whether punchr may control Finder. If you refuse, each folder fails with a message pointing to System Settings → Privacy & Security → Automation, where you can allow it later.
- **Files wear looks too, within limits.** A regular file can wear tags (Finder shows the colour's dot) and a comment. Stamps and icons are for folders only: a look that has one fails on a file with `a file wears no stamp or icon` and writes nothing to it. A Finder alias is a file and wears the tags itself. Symbolic links are never followed.
- **Icons are shared.** Folders on one volume struck together share one icon file of about 20 KB, through hard links.
- **Git will notice custom icons.** A custom icon is a hidden `Icon\r` file inside the folder, so git lists it as untracked. Add `Icon?` to your global gitignore.

## Shelves

A **shelf** is a row in Finder's sidebar, next to iCloud Drive and OneDrive, with a name and SF Symbol of your own. It holds Finder aliases of folders and files that stay where they are. A punch declares its shelves, and nothing is written on the items a shelf links to.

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

Like `strike`, these show a plan and ask first. The first time a shelf is set up, Finder shows a banner inside its row: click **Enable** once. After that:

- Changes appear in an open Finder window within a second.
- A file dropped onto a shelf bounces back.
- An alias follows its folder when the folder is moved or renamed.
- `punchr shelves` marks a link whose target is gone as `missing`.

Pick symbol names from Apple's SF Symbols app; punchr can't check them.

**How shelves work underneath.** macOS takes a sidebar row's symbol from an app's extension, so one symbol per row means one small app per shelf. punchr makes each one from a template inside Punchr.app and keeps it in `~/Library/Application Support/punchr/Shelves/`.

- **After `brew upgrade punchr`,** run `punchr shelves --refresh` to rebuild them; they stay enabled.
- **To clean up,** `punchr shelves --tidy` removes shelves that no punch declares any more. macOS keeps an empty 32 KB folder per removed shelf in `~/Library/Containers/local.punchr.shelf.*`; Finder can move these to the Bin.

## Volume icons

A drive can wear the system's own drive icon with an SF Symbol badge at the lower right, drawn the way Finder draws its own badges. punchr asks macOS which drive picture fits the volume (`External`, `Internal` or `Removable`) at the moment of the call, so the icon always matches the system's style.

```
punchr volume <mount point> --badge <SF Symbol> [--force] [--json]   badge the volume's icon
punchr volume <mount point> --clear [--force] [--json]               take it off
```

The path must be a volume's mount point, such as `/Volumes/Projects`. As with `strike`, it shows the plan and asks first at a terminal. `--force` writes, and with `--json` or in a pipe it stops at the plan.

`--json` answers `{ "path": …, "changes": [ "+ badge externaldrive" ], "error": … }`. `changes` is empty when the volume already wears exactly that icon. `error` appears only on failure, with exit status 1. A bad call prints the usage and exits 2.

What it writes and when:

- **The icon file.** A hidden `.VolumeIcon.icns` of about 90 KB at the volume's root, with the custom-icon bit set in the root's Finder information.
- **Where it shows.** On the desktop and in Finder windows. The sidebar always draws a plain outline.
- **Someone else's icon.** `--clear` removes only an icon punchr wrote. Another `.VolumeIcon.icns` stays, and `--badge` over one says `− icon (not punchr's)` in its plan.
- **After an OS update.** If the update changes the drive pictures, the next call finds the difference and rewrites the icon once.

## The name, and the mark

punchr is named for type founding. A letter's punch is cut once in steel, then struck into every matrix that casts that letter. A punch here works the same way: written once, then struck onto every folder that wears its looks.

The mark is the other kind of punch: a railway conductor's. Each conductor once carried a punch with a die of its own shape, and the railway kept the shape on file, so the hole in a ticket showed who had checked it. punchr's die cuts folders.

## Documentation

This page is the manual. Behind it:

- **The specifications:** each feature was specified before it was built: [punch and strike](specs/001-punch-and-strike/spec.md), [live comments](specs/002-live-comments/spec.md), [files](specs/003-files-wear-tags/spec.md), [shelves](specs/004-shelves/spec.md) and [volume icons](specs/005-volume-icons/spec.md).
- **The notes:** what was measured along the way, [dated](notes/).

## Status

- **Written looks work.** That means tags, stamps, icons and Finder comments, on folders and on files, through `read`, `strike` and `clear`. They were checked on scratch folders and by eye in Finder. Comments came in 0.2.0 and files in 0.3.0.
- **Shelves work.** These are rows of your own in Finder's sidebar (see [Shelves](#shelves)).
- **Volume icons work.** A drive can wear the system's own drive icon with a small badge (see [Volume icons](#volume-icons)).
- **Live badges don't work yet.** These are looks drawn by Finder itself that follow a state as it changes (ahead, behind, dirty, syncing), with nothing written to disk. The Finder extension exists, but so far it draws only one test badge, on any folder named `lean-a` under your home. The feed file that will drive it isn't written yet.

## Working on it

punchr needs macOS 26 (Tahoe) and the Command Line Tools. No Xcode, no developer account.

```sh
./build.sh            # builds build/Punchr.app, ad-hoc signed, the extensions sandboxed, the shelf template inside; build/punchr is the command
./build.sh check      # also runs the checks, in a temporary folder
./build.sh register   # also registers it with Launch Services and PlugInKit
```

The Finder extension is needed only for badges. To try it:

1. Enable it in System Settings → General → Login Items & Extensions, or with `pluginkit -e use -i local.punchr.findersync`.
2. Restart Finder with `killall Finder`. Finder loads extensions only when it starts.

`experiments/lean-icon.ts` writes a hand-made 5 KB folder icon and hard-links it into several folders (Deno).

## License

[MIT](LICENSE)
