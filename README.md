# BloodNote

A quiet, minimal Markdown notes app for Linux and Windows, written in
[Blood](https://github.com/anomalyco/blood).

**This is an early preview**, but writing, saving, the note list, search and deleting all work.

## Your notes

Each note is a plain Markdown file in the `Notes` folder in your home folder. To use another folder, set
`BLOODNOTE_DIR` to its path.

- Notes save by themselves when you pause, leave the window, start a new note or close the app.
- The first line names the file, and the file is renamed when that line changes. Files you named
  yourself keep their names.
- The list (Ctrl+\) shows the note changed last at the top. In a narrow window it opens over
  the page, and only for as long as you need it.
- Search (Ctrl+P) looks in names and text, for all the words you type, in any order. Opening a match
  takes you to the words.
- A deleted note moves to the `.trash` folder inside your notes folder. Ctrl+Shift+D brings back what
  you deleted since starting the app. For older ones, move the file back yourself. BloodNote never
  empties the trash.
- If another program changes a note while you are editing it, both versions are kept, in separate
  files.
- BloodNote remembers your theme and whether the list was open. That is kept outside your notes, in
  `~/.local/state/bloodnote` on Linux and `%LOCALAPPDATA%\bloodnote` on Windows. With `BLOODNOTE_DIR`
  set, it is kept in that folder instead, in a file called `.bloodnote`.
- If a note can't be saved, for example because its file is read-only, a red line says so, and BloodNote won't close without a warning.

## Install on Windows

You need 64-bit Windows 10 or 11 and a processor with AVX2 (roughly 2013 or newer).

1. Install Git, Clang and Microsoft's C++ tools. In PowerShell:

   ```powershell
   winget install Git.Git
   winget install LLVM.LLVM --version 21.1.8
   winget install Microsoft.VisualStudio.2022.BuildTools --override "--wait --passive --add Microsoft.VisualStudio.Workload.VCTools --includeRecommended"
   ```

   Clang 21.1.8 is the version Blood's interface library has been reported to work with on Windows.

2. Install Blood 0.0.22. Its installer needs no administrator rights:

   ```powershell
   Invoke-WebRequest https://raw.githubusercontent.com/anomalyco/blood/v0.0.22/tools/install/install.ps1 -OutFile install-blood.ps1
   powershell -ExecutionPolicy Bypass -File install-blood.ps1 -Version 0.0.22
   ```

3. In a new PowerShell window, get the code, build it and add it to your Start menu:

   ```powershell
   git clone https://github.com/akimess/BloodNote.git
   cd BloodNote
   powershell -ExecutionPolicy Bypass -File tools\windows.ps1 install
   ```

   It installs for you alone, in `%LOCALAPPDATA%\Programs\BloodNote`.

To update, close BloodNote, run `git pull` and then the last command again. With `remove` instead of
`install`, it takes the app away and leaves your notes and settings.

To build without installing, use `build`. The app is then `build\BloodNote.exe`, and needs the `fonts`
folder beside it. A console window opens with it, unless you add `-NoConsole`.

If you use Claude Code on Windows, start it in this folder and ask it to follow
[`WINDOWS.md`](WINDOWS.md). It covers setup, building, testing and reporting.

If the app keeps the processor busy after the mouse moves over it, try software drawing:
`$env:BLOOD_UI_PREFER_WARP = "1"`, then start it again.

## Install on Linux

On Arch or Omarchy, install [Blood 0.0.22](https://github.com/anomalyco/blood/releases/tag/v0.0.22), then:

```sh
tools/setup-linux.sh       # once: clang, lld and wgpu-native; asks for your password
tools/install-linux.sh     # builds BloodNote and puts it in your app menu
```

To update, get the new code and run `tools/install-linux.sh` again, also while BloodNote is open.
`tools/install-linux.sh remove` takes the app away and leaves your notes and settings.

To build without installing:

```sh
blood pkg fetch
BLOOD_CC="$PWD/tools/cc" blood build -o build/bloodnote
./build/bloodnote
```

`tools/cc` works around a Blood bug on Linux; the file explains what it does.

## Keys

| Key | Does |
|---|---|
| Ctrl+N | New note |
| Ctrl+\ | Show or hide the list of notes |
| Ctrl+P | Find a note by any words in it |
| Ctrl+D | Delete the open note, without asking |
| Ctrl+Shift+D | Bring back the note deleted last |
| Alt+Down, Alt+Up | Open the next note in the list, or the one above |
| Ctrl+T | Switch between night and paper |
| Ctrl+Z, Ctrl+Y | Undo, redo |
| Ctrl+C, Ctrl+X, Ctrl+V, Ctrl+A | Copy, cut, paste, select all |
| Tab, Shift+Tab | Indent or outdent a list item |
| Ctrl+Q | Quit |

## Fonts

iA Writer Quattro S, under the SIL Open Font License 1.1 (`assets/fonts/LICENSE.md`).
