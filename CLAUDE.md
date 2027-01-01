# BloodNote

A minimal, good-looking Markdown notes app for Linux and Windows, written in
[Blood](https://github.com/anomalyco/blood) 0.0.30. Using Blood is a deliberate choice, so don't
propose another language or toolkit.

**On Windows, read `WINDOWS.md` first.** It covers setup, building, testing and what to report.

## State

Writing works (Markdown styling with to-do boxes and links, its marks hidden except where the cursor is, selection, clipboard, undo, two themes),
and so do saving to plain `.md` files in the user's `Notes` folder and the folders in it, links between notes that follow a new name or place, a list of notes to link to after `[[`, the list of notes
at the side, a tree with buttons for new notes and folders, also inside other folders, pictures from this computer that can be pasted and copied, quick search, finding and replacing words in the open note (Ctrl+F, Ctrl+H), moving notes and renaming folders, pinned notes, a word count, deleting to a `.trash` folder, and two panels: the keys (F1) and the settings (Ctrl+,). The app
opens the note that was open last, or else the one changed last, and remembers the settings, the window size, the list with its open folders, and the pins. Tables aren't drawn.

**Set `BLOODNOTE_DIR` to a scratch folder whenever you run the app**, so tests never touch the user's
real notes.

## Layout

| Path | Holds |
|---|---|
| `src/main.blood` | Window, fonts, event loop |
| `src/app/app.blood` | App state, messages, and when to save |
| `src/app/clipboard.blood` | Cutting, copying and pasting |
| `src/app/copied.blood` | Pictures on the clipboard: taking them from other programs, handing them over, and pasting picture files |
| `src/app/browser.blood` | Opening links |
| `src/app/lookup.blood` | Finding words in the open note: the bar's state and moving between matches |
| `src/app/pictures.blood` | Pictures in the open note: finding their files, reading and turning them, and which ones to keep ready |
| `src/app/settings.blood` | The remembered settings, list, open folders and pins |
| `src/app/fonts.blood` | The fonts on offer, and their italics |
| `src/app/panes.blood` | The keys and the settings: what the two panels hold and do |
| `src/notes/library.blood` | Notes on disk: finding them in folders, reading, saving, naming |
| `src/notes/notes.blood` | The list of notes and folders, and moving between notes |
| `src/notes/folders.blood` | Making folders, also in other folders, renaming and removing them, starting notes in them, and moving notes |
| `src/notes/search.blood` | Quick search: matching, ranking and opening |
| `src/notes/links.blood` | Links between notes: what they mean, changing them when a name changes, and the list after `[[` |
| `src/notes/pins.blood` | Pinned notes: their order, and keeping up with new names |
| `src/notes/trash.blood` | Deleting notes and bringing them back |
| `src/editor/buffer.blood` | Text, selection, undo |
| `src/editor/markdown.blood` | Reading Markdown: kinds of lines, bold, links, pictures, code |
| `src/editor/layout.blood` | Line wrapping, hiding the marks away from the cursor, the type of each line, room for pictures, text measuring |
| `src/editor/format.blood` | Ctrl+B, Ctrl+I, to-dos, and links from pasted addresses |
| `src/editor/find.blood` | Where words are in a text |
| `src/editor/count.blood` | Counting words, without the Markdown |
| `src/editor/editor.blood` | Keys, mouse, scrolling |
| `src/views/views.blood` | Everything drawn on screen, except the panels |
| `src/views/panes.blood` | The two buttons and their panels |
| `src/views/icons.blood` | The small drawings in the list |
| `src/views/theme.blood` | Colours |
| `src/views/titlebar.blood` | The title bar's colours on Windows 11 |
| `*_tests.blood` | Tests, beside the code they cover |
| `assets/` | The bundled fonts, the app icon, the README's pictures, and what goes into the Linux and Windows downloads |
| `tools/` | Setup, build, install and release scripts |
| `reports/` | The latest test report from Windows. It describes the user's PC, so it is never committed |

Keep `package.blood` and `package.lock` in the main folder: Blood looks for sources below them. A file's
`namespace` line, not its folder, decides what it belongs to.

A note's name is its path inside the notes folder, with `/` on every system: `Travel/Rome.md`. Use
`folder_of`, `label_of` and `path_of` in `library.blood` instead of cutting names up by hand.

Whatever moves the cursor or the selection must call `Editor.uncover` after it, so that the right marks show.
While the mouse button is down that waits, or the text would move under the pointer.

Whatever gives a note or a folder another name must call `State.mend` after it, so that links in other notes
follow. It changes files that nobody has open, so it only writes with `Note.amend`, which refuses if the file
isn't what was just read.

The app makes no network requests, and pictures must not change that. On Windows even a path such as
`//server/a.png` contacts another computer, so `picture_file` refuses those.

## Commands

| | Windows | Linux |
|---|---|---|
| Check | `tools\windows.ps1 check` | `blood check` |
| Test | `tools\windows.ps1 test` | `blood test` |
| Build | `tools\windows.ps1 build` | `blood build -o build/bloodnote` |

On Linux, set `BLOOD_CC=/usr/lib/llvm22/bin/clang` first. Clang 23.1.0 to 23.1.6 can build some loops wrongly, and
Blood warns about it. The Linux scripts use Clang 22 by themselves.

`tools/install-linux.sh` and `tools\windows.ps1 install` put the app into the user's home folder and
menu, so run them only if the user agrees. `tools/release-linux.sh VERSION` makes the Linux download in
`build/`, with `tools/install-linux.sh` inside it as `install.sh`. `tools/release-windows.sh VERSION FOLDER`, also on
Linux, makes the two Windows downloads from an app that was built on Windows: the zip, and the installer from
`tools/installer.nsi`. Blood gets missing packages by itself.

`blood lint` also reports on Blood's own packages. Only lines about `bloodnote` or files in this
repository matter.

A new or changed key also belongs in `KEYS` in `src/app/panes.blood` and in the README's table.

## Rules

- Stay on Blood 0.0.30 and leave `package.lock` alone unless the user asks for an upgrade.
- Don't switch off or trick Blood's safety checks to get a build through.
- Ask the user before committing, pushing, or posting anything to Blood's repository.
- Never overwrite a file whose contents the app has not seen, and never drop a failed save silently.
- Add a test for each bug you fix or behaviour you add.

## Learning Blood

Blood is new, so don't guess its syntax. For the matching version, read
`skills/blood/references/language.md`, `docs/guide/ui.md` and `pkg/ui/examples/` in
https://github.com/anomalyco/blood/tree/v0.0.30. `blood map --sig FILE` lists a file's functions.

A `view_escapes` error usually means a slice such as `s[a..b]` was passed straight to a function that
keeps it. Copy it first: `let x: str = s[a..b].clone()`.
