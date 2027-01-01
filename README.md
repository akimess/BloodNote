<h1 align="center">
  <img src="assets/icon/bloodnote.svg" width="112" alt=""><br>
  BloodNote
</h1>

<p align="center">
  <b>A quiet place to write.</b><br>
  Plain Markdown notes for Linux and Windows.
</p>

<p align="center">
  <a href="#install">Install</a> &nbsp;·&nbsp;
  <a href="#keys">Keys</a> &nbsp;·&nbsp;
  <a href="#your-notes-are-just-files">Your notes</a> &nbsp;·&nbsp;
  <a href="#good-to-know">Good to know</a>
</p>

<p align="center">
  <img src="assets/readme/bloodnote.png" width="900" alt="BloodNote with a bread recipe open and the list of notes beside it. The list is a tree: a pinned note on top, then folders, one of them with another folder in it, then the other notes. The recipe has headings, a photo of two sourdough loaves, to-dos with boxes to tick, a link, code, and bold, italic and struck out words, all without Markdown marks. Only the words with the cursor in them show the stars around them. The left half shows the dark theme, the right half the light one. Two small buttons, Aa and a question mark, sit in the bottom right corner.">
</p>

<table>
  <tr>
    <td width="50%" valign="top">
      <p><b>Only the page</b></p>
      <p>No toolbars, just two quiet buttons in the corner: one for the few settings there are, one for the keys. Markdown marks stay out of sight until your cursor is on the words they belong to. The list of notes appears when you ask for it, and steps aside when the window gets small.</p>
    </td>
    <td width="50%" valign="top">
      <p><b>Saves by itself</b></p>
      <p>Whenever you pause, switch windows or close the app. If saving ever fails, BloodNote says so and won't close without a warning.</p>
    </td>
  </tr>
  <tr></tr>
  <tr>
    <td valign="top">
      <p><b>Hard to lose anything</b></p>
      <p>Deleted notes go to a trash folder that is never emptied. If another program changes the note you're writing, both versions are kept.</p>
    </td>
    <td valign="top">
      <p><b>Night and paper</b></p>
      <p>Two calm themes, one key apart: <kbd>Ctrl</kbd> <kbd>T</kbd>. Headings, <b>bold</b>, <i>italics</i>, links and code take shape as you type, and to-dos get a box to tick.</p>
    </td>
  </tr>
</table>

## Find it by any word you remember

Press <kbd>Ctrl</kbd> <kbd>P</kbd> and type. BloodNote looks in names and text, for all your words in any order, and takes you straight to them.

Inside a long note, <kbd>Ctrl</kbd> <kbd>F</kbd> marks every place with the words you type and counts them.

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="assets/readme/search-night.png">
    <img src="assets/readme/search-paper.png" width="900" alt="Searching for bread finds five notes, one of them in a folder, most with the words around the match.">
  </picture>
</p>

## Your notes are just files

Each note is a plain `.md` file in the `Notes` folder in your home folder, or in folders inside it. There is no account, no cloud and no database, so any other editor can open them too.

```
Notes/
├── Travel/              folders open and close in the list
│   ├── Italy/           and can have folders in them
│   ├── Rome.md
│   └── harbour.jpg      a picture that Rome.md shows
├── Sunday bread.md      the first line names the file
└── .trash/              deleted notes wait here
```

<details>
<summary><b>More about names, the trash and settings</b></summary>
<br>

- **Names:** a note's file is renamed when its first line changes. Files you named yourself keep their
  names.
- **Links between notes:** when a note or a folder gets another name or place inside BloodNote, links to it in
  your other notes are changed to match. Only the address changes, never your words, and a line at the bottom
  says in how many notes. A read-only note keeps its links, and that line names it.
- **New notes and folders:** the buttons above the list find a note, start a new one, and make a folder.
  Point at a folder for the same inside it: its page button starts a note there, and its folder button makes
  a folder in that folder, as deep as you like. `Travel/Italy` as a name makes both at once.
- **Changing folders:** pointing at a folder also shows a pencil to rename it, and a bin if it is empty. Press <kbd>Ctrl</kbd> <kbd>Shift</kbd> <kbd>M</kbd> to move the open note to another folder (or create one on the fly). Its pictures stay where they are, and its links to them still work. Hidden folders, links to
  folders, and folders that only hold other files, such as pictures, are left out.
- **Trash:** <kbd>Ctrl</kbd> <kbd>Shift</kbd> <kbd>D</kbd> brings back what you deleted since starting the
  app. For older notes, move the file out of `.trash` yourself. It has the same folders as your notes.
- **Another folder or file:** set `BLOODNOTE_DIR` to a folder's path, or pass a folder or `.md` file path on the command line (`bloodnote path/to/note.md`). A path on the command line
  leaves the pins, open folders and last note of your usual folder as they are. For a file outside your
  notes folder, the list only shows the notes beside it.
- **Settings:** press <kbd>Ctrl</kbd> <kbd>,</kbd> for the theme, font, text size, line spacing, line
  width and focus mode. You see each change on your own note. BloodNote also remembers your window size and last open note. Settings are kept outside your notes, in
  `~/.local/state/bloodnote` on Linux and `%LOCALAPPDATA%\bloodnote` on Windows. With `BLOODNOTE_DIR`
  set, they are kept in that folder instead, in a file called `.bloodnote`.
- **Another font:** the settings offer well-known fonts that your computer has. For any other installed
  font, close BloodNote and put its name in that file, like `font = Comic Neue`.

</details>

## Install

> [!NOTE]
> BloodNote is an early preview. There are ready-made downloads for Windows and Linux.

<details>
<summary><b>Windows 10 or 11</b></summary>
<br>

You need 64-bit Windows 10 or 11 and a processor with AVX2 (roughly 2013 or newer).

**Install it:** get the file that ends in `setup.exe` from the
[latest release](https://github.com/akimess/BloodNote/releases/latest) and open it. It puts BloodNote in your
Start menu, for you alone and without an administrator. To update, do the same with the new version. To take
BloodNote away, use **Installed apps** in the Windows settings. Your notes and settings stay either way.

**Or without installing:** get the `.zip`, unpack the whole folder where you want to keep it, and open
`BloodNote.exe`. It needs the other files beside it to start. To update, close BloodNote and replace the folder.

Windows may warn you about either one, because they aren't signed. Choose **More info**, then **Run anyway**.

**Or build it yourself**, which also adds it to your Start menu:

1. Install Git, Clang and Microsoft's C++ tools. In PowerShell:

   ```powershell
   winget install Git.Git
   winget install LLVM.LLVM --version 21.1.8
   winget install Microsoft.VisualStudio.2022.BuildTools --override "--wait --passive --add Microsoft.VisualStudio.Workload.VCTools --includeRecommended"
   ```

   Clang 21.1.8 is the version Blood's interface library has been reported to work with on Windows.

2. Install Blood 0.0.30. Its installer needs no administrator rights:

   ```powershell
   Invoke-WebRequest https://raw.githubusercontent.com/anomalyco/blood/v0.0.30/tools/install/install.ps1 -OutFile install-blood.ps1
   powershell -ExecutionPolicy Bypass -File install-blood.ps1 -Version 0.0.30
   ```

3. In a new PowerShell window, get the code, build it and add it to your Start menu:

   ```powershell
   git clone https://github.com/akimess/BloodNote.git
   cd BloodNote
   powershell -ExecutionPolicy Bypass -File tools\windows.ps1 install
   ```

   It installs for you alone, in `%LOCALAPPDATA%\Programs\BloodNote`.

To update your own build, close BloodNote, run `git pull` and then the last command again. With `remove`
instead of `install`, it takes the app away and leaves your notes and settings.

To build without installing, use `build`. The app is then `build\BloodNote.exe`, and needs the `fonts`
folder and `vcruntime140.dll` beside it. A console window opens with it, unless you add `-NoConsole`.

If the app keeps the processor busy after the mouse moves over it, try software drawing:
`$env:BLOOD_UI_PREFER_WARP = "1"`, then start it again.

</details>

<details>
<summary><b>Linux</b></summary>
<br>

You need a 64-bit Intel or AMD processor with AVX2 (roughly 2013 or newer) and a fairly recent system: Ubuntu
24.04, Debian 13, Fedora 39, or an up-to-date Arch Linux or Omarchy.

**Download it:** get the `linux-x64.tar.gz` from the
[latest release](https://github.com/akimess/BloodNote/releases/latest), then:

```sh
tar -xzf BloodNote-*-linux-x64.tar.gz
BloodNote/install.sh     # puts it in your app menu; asks for no password
```

It installs for you alone, in `~/.local`, so you can delete the unpacked folder afterwards. To update, do the
same with the new version. `BloodNote/install.sh remove` takes the app away and leaves your notes and settings.
To try it without installing, run `BloodNote/bloodnote`.

**Or build it yourself** on Arch Linux or Omarchy. Install [Blood 0.0.30](https://github.com/anomalyco/blood/releases/tag/v0.0.30), then:

```sh
git clone https://github.com/akimess/BloodNote.git
cd BloodNote
tools/setup-linux.sh       # once: clang 22, lld and wgpu-native; asks for your password
tools/install-linux.sh     # builds BloodNote and puts it in your app menu
```

To update, get the new code and run `tools/install-linux.sh` again, also while BloodNote is open.
`tools/install-linux.sh remove` takes the app away and leaves your notes and settings.

To build without installing:

```sh
export BLOOD_CC=/usr/lib/llvm22/bin/clang     # some versions of Clang 23 can build loops wrongly
blood pkg fetch
blood build -o build/bloodnote
./build/bloodnote
```

</details>

## Keys

| Press | To |
|---|---|
| <kbd>Ctrl</kbd> <kbd>N</kbd> | New note, like the page button above the list |
| <kbd>Ctrl</kbd> <kbd>Shift</kbd> <kbd>N</kbd> | New note in the same folder as the open one |
| <kbd>Ctrl</kbd> <kbd>Shift</kbd> <kbd>L</kbd> | New folder, like the folder button above the list |
| <kbd>Ctrl</kbd> <kbd>Shift</kbd> <kbd>M</kbd> | Move the open note to another folder (or create one) |
| <kbd>Ctrl</kbd> <kbd>P</kbd> | Find a note by any words in it |
| <kbd>Ctrl</kbd> <kbd>F</kbd> | Find words in the open note. <kbd>Enter</kbd> / <kbd>↓</kbd> goes to the next place, <kbd>Shift</kbd> <kbd>Enter</kbd> / <kbd>↑</kbd> to the one before |
| <kbd>Ctrl</kbd> <kbd>H</kbd> | Find and replace in the open note (<kbd>Tab</kbd> goes to the other field, <kbd>Enter</kbd> replaces one, <kbd>Ctrl</kbd> <kbd>Enter</kbd> replaces all) |
| <kbd>Ctrl</kbd> <kbd>&#92;</kbd> | Show or hide the list of notes |
| <kbd>Alt</kbd> <kbd>↓</kbd> &nbsp; <kbd>Alt</kbd> <kbd>↑</kbd> | Open the next note in the list, or the one above |
| <kbd>Ctrl</kbd> <kbd>Shift</kbd> <kbd>P</kbd> | Pin the open note to the top of the list, or unpin it |
| <kbd>Ctrl</kbd> <kbd>D</kbd> | Delete the open note, without asking |
| <kbd>Ctrl</kbd> <kbd>Shift</kbd> <kbd>D</kbd> | Bring back the note deleted last |
| <kbd>Ctrl</kbd> <kbd>Shift</kbd> <kbd>W</kbd> | Count the words in the note, or in the selection. Markdown marks don't count |
| <kbd>Ctrl</kbd> <kbd>Shift</kbd> <kbd>R</kbd> | Reveal the open note's folder and copy its file path |
| <kbd>Ctrl</kbd> <kbd>T</kbd> | Switch between night and paper |
| <kbd>Ctrl</kbd> <kbd>Shift</kbd> <kbd>F</kbd> | Toggle focus mode (dims paragraphs other than the active one) |
| <kbd>Ctrl</kbd> <kbd>+</kbd> &nbsp; <kbd>Ctrl</kbd> <kbd>−</kbd> &nbsp; <kbd>Ctrl</kbd> <kbd>0</kbd> | Larger, smaller or usual text size |
| <kbd>Ctrl</kbd> <kbd>,</kbd> | Open the settings, like the **Aa** button |
| <kbd>F1</kbd> | Show these keys, like the **?** button |
| <kbd>Ctrl</kbd> <kbd>B</kbd> &nbsp; <kbd>Ctrl</kbd> <kbd>I</kbd> | Bold or italic, and back |
| <kbd>Ctrl</kbd> <kbd>E</kbd> &nbsp; <kbd>Ctrl</kbd> <kbd>`</kbd> | Inline code, and back |
| <kbd>Ctrl</kbd> <kbd>Shift</kbd> <kbd>X</kbd> | Strikethrough, and back |
| <kbd>Ctrl</kbd> <kbd>Enter</kbd> | Make a to-do, or tick it. A click on its box does too |
| <kbd>[</kbd> <kbd>[</kbd> | Link to another note. Type a part of its name and press <kbd>Enter</kbd> |
| <kbd>Ctrl</kbd> and a click | Open a web/mail link, or a relative `.md` note in your `Notes` folder |
| <kbd>Tab</kbd> &nbsp; <kbd>Shift</kbd> <kbd>Tab</kbd> | Indent or outdent list items (single line or selection) |
| <kbd>Ctrl</kbd> <kbd>C</kbd> &nbsp; <kbd>Ctrl</kbd> <kbd>V</kbd> | Copy or paste, also pictures |
| <kbd>Ctrl</kbd> <kbd>Z</kbd> &nbsp; <kbd>Ctrl</kbd> <kbd>Y</kbd> | Undo or redo |
| <kbd>Ctrl</kbd> <kbd>Home</kbd> / <kbd>↑</kbd> &nbsp; <kbd>Ctrl</kbd> <kbd>End</kbd> / <kbd>↓</kbd> | Jump to the top or bottom of the note |
| <kbd>Esc</kbd> | Close search, find, move, the folder field, panels or the list |
| <kbd>Ctrl</kbd> <kbd>Q</kbd> | Quit |

Undo, redo, copy, cut, paste and select all are where you expect them. <kbd>Enter</kbd> carries a list or a to-do on, and ends it from an empty line. Paste a web address over selected words to turn them into a link.

To link to another note, type `[[`. A list of your notes comes up, and the more you type, the shorter it gets. The one you choose becomes an ordinary Markdown link, which other programs understand too. Writing `[[Rome]]` in full does the same.

Pictures can be copied and pasted too. Paste a screenshot, a picture from a web page, or picture files from your file manager, and each one is saved beside the note and shows on the page. The path of a picture file works as well. To copy a picture out of a note, click it and press <kbd>Ctrl</kbd> <kbd>C</kbd>. On Linux, this takes `wl-clipboard` (Wayland) or `xclip` (X11).

## Markdown

You see bold words, not the stars around them. Put the cursor on a word and its marks show, so you can change them, and they hide again when you leave. The `#` of a heading and the `>` of a quote show while you are on that line, and the backticks around a block of code while you are in it. The file always has all of it.

| Write | For |
|---|---|
| `# Title` &nbsp; `## Smaller` | Headings |
| `**bold**` &nbsp; `*italic*` &nbsp; `~~gone~~` | **Bold**, *italic* and ~~struck out~~ text |
| `- [ ] milk` &nbsp; `- [x] eggs` | To-dos, open and done |
| `- one` &nbsp; `1. one` &nbsp; `> said` | Lists and quotes |
| `[a page](https://example.com)` &nbsp; `[Rome](Travel/Rome.md)` | Links, also to other notes. Plain web addresses work too |
| `![the harbour](harbour.jpg)` | A picture. Click it to see how it is written |
| `` `code` `` | Code in a line. Three backticks above and below make a block |
| `---` | A line across the page |

Pictures can be PNG, JPEG, WebP, GIF or BMP files. Write where the file is, seen from the note or from the `Notes` folder. BloodNote never goes online, so pictures on the web stay links, and moving GIFs stand still.

Tables aren't drawn yet and show as you wrote them. Only links to web pages, mail addresses, and relative `.md` notes inside `Notes` open.

## Good to know

- **Light on your computer:** it uses next to no processor time while you think, and about 100 MB of memory.
- **Tested on** Omarchy and Windows 11. The Linux download was also tried on bare copies of Ubuntu 24.04,
  Debian 13, Fedora 43 and Arch Linux. Windows 10 should work, but nobody has tried it yet.
- **On Linux**, Japanese, Chinese and Korean characters show as empty boxes for now. The file keeps them as
  they are.
- **Notes over 8 MB** aren't opened, and are left as they are. Pasting stops at **4 MB** per note.

## Made with

- [Blood](https://github.com/anomalyco/blood), the language all of BloodNote is written in
- [iA Writer Quattro](https://github.com/iaolo/iA-Fonts), the typeface, under the
  [SIL Open Font License 1.1](assets/fonts/LICENSE.md)

[`CLAUDE.md`](CLAUDE.md) describes the code, and [`WINDOWS.md`](WINDOWS.md) how Claude Code can build and
test BloodNote on Windows.

## Licence

BloodNote is free to use, change and share under the [MIT License](LICENSE). The typeface in `assets/fonts`
is not part of that and keeps its [own licence](assets/fonts/LICENSE.md).
