# BloodNote

A minimal, good-looking Markdown notes app for Linux and Windows, written in
[Blood](https://github.com/anomalyco/blood) 0.0.22. Using Blood is a deliberate choice, so don't
propose another language or toolkit.

**On Windows, read `WINDOWS.md` first.** It covers setup, building, testing and what to report.

## State

Writing works (Markdown styling, selection, clipboard, undo, two themes), and so do saving to plain
`.md` files in the user's `Notes` folder, the list of notes at the side, quick search, and deleting to
a `.trash` folder. The app opens the note changed last, and remembers the theme and the list.

**Set `BLOODNOTE_DIR` to a scratch folder whenever you run the app**, so tests never touch the user's
real notes.

## Layout

| Path | Holds |
|---|---|
| `main.blood` | Window, fonts, event loop |
| `app.blood` | App state, messages, and when to save |
| `notes.blood` | The list of notes, and moving between them |
| `search.blood` | Quick search: matching, ranking and opening |
| `trash.blood` | Deleting notes and bringing them back |
| `clipboard.blood` | Cutting, copying and pasting |
| `settings.blood` | The remembered theme and list |
| `icon.blood` | The window's icon on Windows |
| `library.blood` | Notes on disk: reading, saving, naming |
| `views.blood` | Everything drawn on screen |
| `theme.blood` | Colours |
| `editor/buffer.blood` | Text, selection, undo |
| `editor/layout.blood` | Line wrapping, Markdown line styles, text measuring |
| `editor/editor.blood` | Keys, mouse, scrolling |
| `*_tests.blood` | Tests, beside the code they cover |
| `assets/` | The bundled font and the app icon |
| `tools/` | Setup, build and install scripts |

## Commands

| | Windows | Linux |
|---|---|---|
| Check | `tools\windows.ps1 check` | `blood check` |
| Test | `tools\windows.ps1 test` | `BLOOD_CC="$PWD/tools/cc" blood test` |
| Build | `tools\windows.ps1 build` | `BLOOD_CC="$PWD/tools/cc" blood build -o build/bloodnote` |

`tools/install-linux.sh` and `tools\windows.ps1 install` put the app into the user's home folder and
menu, so run them only if the user agrees. On Linux, run `blood pkg fetch` once in a fresh clone. The Windows script does it for you.

`blood lint` also reports on Blood's own packages. Only lines about `bloodnote` or files in this
repository matter.

## Rules

- Stay on Blood 0.0.22 and leave `package.lock` alone unless the user asks for an upgrade.
- Don't switch off or trick Blood's safety checks to get a build through. `tools/cc` is the one
  agreed exception, for Linux only.
- Ask the user before committing, pushing, or posting anything to Blood's repository.
- Never overwrite a file whose contents the app has not seen, and never drop a failed save silently.
- Add a test for each bug you fix or behaviour you add.

## Learning Blood

Blood is new, so don't guess its syntax. For the matching version, read
`skills/blood/references/language.md`, `docs/guide/ui.md` and `pkg/ui/examples/` in
https://github.com/anomalyco/blood/tree/v0.0.22. `blood map --sig FILE` lists a file's functions.

A `view_escapes` error usually means a slice such as `s[a..b]` was passed straight to a function that
keeps it. Copy it first: `let x: str = s[a..b].clone()`.
