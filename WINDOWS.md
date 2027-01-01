# BloodNote on Windows: instructions for Claude

BloodNote is developed on Linux. Your job is to build it on this Windows PC, test it, and report what
happens. A failure is a useful result, not a mistake on your side.

What is known so far:

- All checks up to 75 worked on Windows 11 on 25 December 2026, with Clang 21.1.8 and Windows SDK
  10.0.26100. The tenth run tried only the clipboard. If this PC still has the last report in
  `reports/windows.md`, compare your results with it, then replace it with your own.
- Not tried on Windows yet: pasting over selected text in a large note (check 76). Checks 1 to 69 and 73
  haven't been repeated since the clipboard changed.
- Checks 78 and 79, and 77 for the app in `build`, worked on 26 December 2026 in a Windows 11 VM without a
  graphics card. Not tried on a real screen yet.
- With Blood 0.0.23, the tests, the build, check 80 and a quick look at search, both themes and moving
  between notes worked in that VM on 26 December 2026. The other checks were done with Blood 0.0.22.
- Checks 82 to 85 worked there too, with all eight known fonts of that VM. For check 85, pictures taken
  about every 65 ms showed no other font. Not tried on a real screen yet.
- With Blood 0.0.24, these worked in that VM on the same day: the tests, the build, `install` and `remove`,
  the icon, checks 78, 86 and 87, saving, renaming, deleting and bringing back a note, search, the list, copy
  and paste. The app now takes about 105 MB there instead of 52, because of the sharper text.
- Checks 89 to 95 worked in that VM on 26 December 2026 with the finished 0.1.4 download, and so did the
  tests. Cascadia Mono has no italics in that VM's Windows. Not tried on a real screen yet.
- Checks 96 to 100 and the tests worked in that VM on 26 December 2026, with the code after 0.1.4. For check
  98 the address came from Edge. Not tried on a real screen yet.
- Checks 101 to 104 and the tests worked in that VM on the same day, with pinned notes and the word count in.
  Not tried on a real screen yet.
- Checks 105 to 112 and the tests worked in that VM on 26 December 2026, with folders and pictures in. A folder
  that leads back to itself was left out of the list, and Windows was never asked for the other computer named
  in a picture's address. Not tried on a real screen yet, nor with folders kept in OneDrive.
- Checks 113 to 119 and the tests worked in that VM on 27 December 2026, with the buttons for new notes and
  folders in. Not tried on a real screen yet.
- Checks 120 to 136 and the tests worked in that VM on 27 December 2026, with moving notes, replacing words,
  other folders and pasted pictures in. Not tried: the wheel in check 128, the clicks on ‹ and › in check 126,
  dragging in check 135, and whether the mail program got the subject in check 129. Not tried on a real screen
  yet.
- Checks 25 to 31, 101 to 109, 113 to 119 and 136 to 140 and the tests worked in that VM on 27 December 2026,
  with the new look of the list in. Not tried on a real screen yet.
- With Blood 0.0.25, the tests and the build worked in that VM on the same day.
- With Blood 0.0.27, the tests, the build and the keys in check 80 worked in that VM on 30 December 2026, and so
  did a quick look at ticking a box, dragging, the list, search, find, both panels, both themes and italics.
  Not tried on a real screen yet.
- Checks 89 to 92, 135 and 141 to 146 and the tests worked in that VM on the same day, with the marks hidden
  away from the cursor. Checks 93 to 95 and 120 to 134 were not repeated since then. Not tried on a real screen
  yet.
- The finished 0.1.7 download opened in that VM on the same day with the settings and pins of 0.1.6. Clicking into
  bold words, ticking a box, a picture, a link to a web page, replacing a word, and new folders and notes worked.
  Not tried on a real screen yet.
- With Blood 0.0.28, which changed how far the wheel scrolls, the tests, the build, checks 10, 29, 52 and 87 and the
  wheel in checks 38 and 128 worked in that VM on 31 December 2026. A notch scrolls 100 points, and quarter
  notches, as a touchpad might send, add up to the same. So did a quick look at copy, cut and paste, ticking a box,
  moving a note with its picture, find, the settings and both themes. Not tried on a real screen or with a real
  touchpad yet.
- Checks 72, 122 and 147 to 153 and the tests worked in that VM on 31 December 2026, with copying and pasting
  pictures in. For check 147 the picture came from Edge, for check 122 the screenshot from Alt+Print Screen, and
  for check 148 a script put the files on the clipboard instead of Explorer. Not tried: Firefox, and Win+Shift+S.
  Not tried on a real screen yet.
- The finished 0.1.8 download opened in that VM on the same day with the settings and pins of 0.1.7. Ticking a box,
  copying a picture from one note into another, pasting a screenshot, and starting it again worked. Not tried on a
  real screen yet.
- With Blood 0.0.30, the tests, the build and checks 149, 150, 154 and 159 to 166 worked in that VM on 1 January
  2027, and so did changing the name of a note that another one links to, moving it, and opening it from there. For
  check 165 `Uninstall.exe` was used, not the Windows settings. Not tried there: check 155, the installer at another
  scaling than 150%, and the warning about an unknown app, which comes up for files from the internet. The wheel
  wasn't tried again, as Blood hasn't changed it since 0.0.28. Not tried on a real screen yet.
- The finished 0.1.9 installer and zip opened in that VM on the same day with the settings, the theme and the pins of
  0.1.8, and checks 157 and 158 worked with them. Not tried on a real screen yet.
- Also not tried: Windows 10, other graphics cards, and Chinese, Japanese or Korean input.

## Ground rules

- **Report app bugs; don't fix them here**, unless the user asks. The Linux side is changing the same
  code. Fixes to `tools\windows.ps1` and this file are welcome.
- Ask the user before installing anything. Some installers show an administrator prompt that only
  they can accept.
- Ask the user before committing or pushing, and never post to Blood's own repository.
- Follow the rules in `CLAUDE.md` too.
- The app saves what you type. **Always set `BLOODNOTE_DIR` to a scratch folder before starting it**, as
  shown in step 3, so the user's real notes are never touched.

## 1. Setup

Start from the newest code: `git switch main`, then `git pull`.

Needs 64-bit Windows 10 or 11 and a processor with AVX2 (roughly 2013 or newer). See what is already
there:

```powershell
powershell -ExecutionPolicy Bypass -File tools\windows.ps1 doctor
```

Install only what it lists as missing, after asking the user, and in this order: Blood doesn't start on a
new Windows until the C++ tools are in. Blood also needs Git to get its packages.

```powershell
# Clang and lld-link
winget install LLVM.LLVM --version 21.1.8

# Microsoft's C++ tools and Windows SDK (several GB)
winget install Microsoft.VisualStudio.2022.BuildTools --override "--wait --passive --add Microsoft.VisualStudio.Workload.VCTools --includeRecommended"

# Blood 0.0.30 (no administrator rights needed)
Invoke-WebRequest https://raw.githubusercontent.com/anomalyco/blood/v0.0.30/tools/install/install.ps1 -OutFile "$env:TEMP\install-blood.ps1"
powershell -ExecutionPolicy Bypass -File "$env:TEMP\install-blood.ps1" -Version 0.0.30
```

If another version of Clang is already installed, try it first and note the version. Run `doctor`
again afterwards and keep its output for the report.

## 2. Build and test

Run these in order. Each command loads the 64-bit C++ tools itself, so a fresh shell each time is
fine. Use a normal PowerShell, not a Developer one. The first run downloads Blood's packages.

| Step | Command | Expect |
|---|---|---|
| Check | `powershell -ExecutionPolicy Bypass -File tools\windows.ps1 check` | `ok: check` |
| Test | `powershell -ExecutionPolicy Bypass -File tools\windows.ps1 test` | `failed=0`, and every test picked has passed |
| Build | `powershell -ExecutionPolicy Bypass -File tools\windows.ps1 build` | `build\BloodNote.exe` and `build\vcruntime140.dll` exist |

If a step fails, save the full output and still try the next one: the app may build even if the tests
don't. Common causes:

| Error mentions | Meaning |
|---|---|
| `outside package root` | The C++ tools weren't loaded. Check `doctor`. |
| `inline assembly keyword ... is not allowed` | This Clang and SDK pair trips a Blood safety check ([issue #214](https://github.com/anomalyco/blood/issues/214)). Try Clang 21.1.8. Don't work around the check. |
| `unresolved external` or `machine type` | Probably 32-bit libraries. Look at `$env:LIB`. |
| `VCRUNTIME140.dll` when starting the app | The file isn't beside `BloodNote.exe`, where `build` and `install` put it, and Windows doesn't have it either ([issue #1470](https://github.com/anomalyco/blood/issues/1470)). |

## 3. Try the app

Start it with a scratch notes folder, and so that you keep any error output:

```powershell
$env:BLOODNOTE_DIR = "$PWD\build\notes"
$app = Start-Process build\bloodnote.exe -PassThru -RedirectStandardError build\err.txt -RedirectStandardOutput build\out.txt
```

`$app` is gone if your next command runs in a new shell. Get it back with
`$app = Get-Process bloodnote`, and call `$app.Refresh()` before reading its numbers again.

You can send keys with `[System.Windows.Forms.SendKeys]::SendWait('^t')` and take screenshots with
`CopyFromScreen`. Make the capturing process DPI-aware first, or the picture will be cropped or
blurred. **Capture only BloodNote's window**, not the whole desktop, and bring it to the front before
sending keys. Put screenshots in `build\shots`.

Ask the user to try anything you can't drive yourself, and mark those results as theirs.

| # | Do this | Expect |
|---|---|---|
| 1 | Start the app | A dark page headed "Welcome to BloodNote", in iA Writer Quattro (a clean typeface with wide, even letters) |
| 2 | Look closely at the text | Sharp, at this screen's scaling. Note the scaling percentage |
| 3 | Press Ctrl+T twice | Changes to a warm light page, then back. The title bar follows |
| 4 | Press Ctrl+End, type until the page scrolls, then Ctrl+Home | Every letter appears, the page follows the red cursor, and Ctrl+Home returns to the very top |
| 5 | On a new line, type `* one`, Enter, `two`, Enter, Enter, `after` | The second line starts with `* ` by itself, and the list ends before `after` |
| 6 | Press Ctrl+Z until nothing changes, then Ctrl+Y | The original text comes back exactly, then the edits return |
| 7 | Click, double-click a word, drag over several lines | The cursor lands where clicked, the word is selected, the lines are selected |
| 8 | Copy, cut and paste, also to and from Notepad | Text is unchanged, including `café 日本 👋`. Copied line breaks are CRLF on the clipboard |
| 9 | Look at `日本 👋` in BloodNote | Real characters. `日本` shows as empty boxes on Linux |
| 10 | Scroll with the wheel, both ways | Moves every notch |
| 11 | Resize the window, narrow and wide | Text wraps again, and the column stays centred |
| 12 | If a Chinese, Japanese or Korean keyboard is set up, type with it | Finished words are inserted. The unfinished text is not shown yet; that's known |
| 13 | Press Ctrl+Q | The app closes with exit code 0 |

Then saving, starting with an empty scratch folder. Look at the files themselves, not only the window:

| # | Do this | Expect |
|---|---|---|
| 14 | Start the app, look around, close it | No file is made |
| 15 | Ctrl+N, type `# Groceries`, Enter, `milk`, wait 2 seconds | `Groceries.md` holds that text, and the title bar says Groceries |
| 16 | Change the first line to `# Plans: a/b?`, move to the next line, type, wait | The file is now `Plans a b.md`, and `Groceries.md` is gone |
| 17 | Change only its capitals, to `# PLANS: a/b?`, and do the same | The file is `PLANS a b.md`, with nothing lost |
| 18 | Ctrl+N, and give a second note the same first line | It becomes `PLANS a b 2.md` |
| 19 | Type, then at once close with the X button. Start again | The text is there, and the same note opens |
| 20 | Change the open note in Notepad, save, then click on BloodNote | It shows the change |
| 21 | Type in BloodNote, and within half a second overwrite the file from a script | Two files, each with its own version, and a line at the bottom that says so |
| 22 | Hold the file open with `[IO.File]::Open($path, 'Open', 'Read', 'None')`, then type | A red "Not saved" line. The X button doesn't close the app the first time, but does when clicked again two seconds later |
| 23 | Release the file and wait 6 seconds | The text is saved, and the red line goes away |
| 24 | Close the app, change a note's line endings to CRLF, open it and add a line | Every line still ends in CRLF |

Then the list of notes. Keep the notes from above, and add enough to scroll:
`1..60 | ForEach-Object { Set-Content "$env:BLOODNOTE_DIR\Extra $_.md" "# Extra $_" }`

| # | Do this | Expect |
|---|---|---|
| 25 | Press Ctrl+\ | A list on the left, last changed first, with the open note on a lighter bar (darker in the paper theme). Pressing it again hides the list. Note the keyboard layout, as some have no easy `\` key |
| 26 | Click another note and type at once | It opens, and the typing goes into the page |
| 27 | Move the cursor in a note, press Alt+Down, then Alt+Up | The next note opens, then the first one again with the cursor and undo as you left them. No Windows menu opens and nothing beeps |
| 28 | Type in a note far down the list and wait 2 seconds | It moves above the other loose notes, and the list scrolls up with it |
| 29 | Scroll with the pointer over the list, then over a long page | Only the one under the pointer moves |
| 30 | Make the window as narrow as it goes and press Ctrl+\ | The list covers part of the page. Picking a note, clicking the page or pressing Escape puts it away |
| 31 | Give a note a very long first line | Its title is cut short with an ellipsis |
| 32 | Lock the open note's file as in 22, type, then click another note | It stays on the note, with a red "Not saved" line. Release the file and it saves |
| 33 | Mark the open note's file read-only with `Set-ItemProperty $path IsReadOnly $true`, then type. Clear the mark again and wait 6 seconds | A red line says the note is read-only, and the file is unchanged and still read-only. Once cleared, the text is saved |

Then quick search, with the same notes:

| # | Do this | Expect |
|---|---|---|
| 34 | Press Ctrl+P | A panel with a search field, and the notes changed last under it, without the open one. The page behind it is dimmed |
| 35 | Type a word that is only in the text of one note | That note is listed, with the line that matches and the word in brighter ink |
| 36 | Press Enter | The note opens with the cursor at that word, and typing goes into the page |
| 37 | Search with two words in the wrong order, in capitals, and for a word in Cyrillic | All find their note |
| 38 | Type `extra`, then use Down, Up and the wheel | The red mark moves and the list scrolls to keep it in view. The page behind doesn't move |
| 39 | Press Escape. Open search again and click beside the panel | Both put search away, and typing goes into the page again |
| 40 | In the field, use Ctrl+A, Ctrl+C, Ctrl+V and Backspace | They work on the field and leave the note alone |

Then warnings. Use a note with a very long first line, and mark its file read-only:

| # | Do this | Expect |
|---|---|---|
| 41 | Type in it and click X once | The whole warning can be read, up to "Close again to discard changes", on as many lines as it needs |
| 42 | Wait 10 seconds, and switch to another window and back | The warning still says that. Typing one more letter takes "Close again" away within 6 seconds, and X warns again |
| 43 | Make the window as narrow as it goes, with the list closed and open | The whole warning can still be read |

Then deleting. Look in the `.trash` folder inside the scratch notes folder too:

| # | Do this | Expect |
|---|---|---|
| 44 | Type in a note and press Ctrl+D at once | The file is in `.trash` with the new text in it. The next note in the list opens, and a line at the bottom says how to undo |
| 45 | Press Ctrl+Shift+D | The note is back and open, with its cursor and undo as they were |
| 46 | Delete two notes, a second apart, then press Ctrl+Shift+D three times | Both come back, the last one first. The third press says there is nothing to bring back |
| 47 | Hold Ctrl+D down for 3 seconds, with a wait of 0.25 s and of 1 s before the key repeats | Only one note is deleted, both times |
| 48 | Delete a note, make a new one with the same first line, and delete that too | Two files in `.trash`, the second with a 2 after its name |
| 49 | Press Ctrl+D on a read-only note, and on one locked as in 22 | Neither is deleted, and a line at the bottom says why |
| 50 | Open search and press Ctrl+D | Nothing is deleted |

And the fixes for the last report:

| # | Do this | Expect |
|---|---|---|
| 51 | Make `Shopping.md` with the first line `# Weekly walrus list`, and search for `walrus` | Its row shows "Weekly walrus list" with the word in brighter ink, and Enter puts the cursor at that word |
| 52 | Search for `extra` and turn the wheel a few notches down, then press Enter | The red mark stays in view, and the marked note is the one that opens |

Then what the app remembers. With `BLOODNOTE_DIR` set, that is in the file `.bloodnote` in the scratch
folder, so the user's own settings are never touched:

| # | Do this | Expect |
|---|---|---|
| 53 | Press Ctrl+T and Ctrl+\, close the app and start it again | The light theme and the open list are back from the first moment, title bar included |
| 54 | Hide the list with Escape, press Ctrl+T, and start again | Dark, with the list hidden |
| 55 | With the list open, make the window as narrow as it goes, then wide again | The list goes away, and comes back with the room |
| 56 | In the narrow window, open and close the list, then start the app again | The list is as it was in the wide window |

Then held keys. Try each with a wait of 1 s before the key repeats:

| # | Do this | Expect |
|---|---|---|
| 57 | Mark a note read-only, type in it, wait for the red line, and hold Ctrl+Q for 3 seconds | The app stays open, with the text and the warning still there |
| 58 | Do the same with Alt+F4, and with a double click on X | The same. Asking once more two seconds later closes the app |
| 59 | Hold Ctrl+P for 3 seconds, then type | Search opens once and stays open, and takes the letters |
| 60 | Hold Ctrl+Z after some typing, and Alt+Down with several notes | Both keep going while the key is down |

And the fixes for the last report:

| # | Do this | Expect |
|---|---|---|
| 61 | With unsaved text in a read-only note, click X about once a second | The third click closes the app |
| 62 | Mark `.bloodnote` read-only and press Ctrl+T | The theme changes, a line says "Can't remember this for next time", and the file stays as it was |

Last, the normal folders. Do this in a new PowerShell window. Set `USERPROFILE` and `LOCALAPPDATA` to two
empty scratch folders there, remove `BLOODNOTE_DIR`, and look at all three before you start the app. That
way the user's own notes and settings are never touched:

| # | Do this | Expect |
|---|---|---|
| 63 | Start the app, write a note, press Ctrl+T, close and start again | The note is in `Notes` in the first folder and the settings are in `bloodnote\settings.txt` in the second. Both come back |

Then the icon: a sheet of paper with a red cursor and two lines.

| # | Do this | Expect |
|---|---|---|
| 64 | Look at `build\BloodNote.exe` in Explorer, with small and with large icons | The icon, sharp at both sizes |
| 65 | Start it, and look at the title bar, the taskbar and Alt+Tab | The same icon in all three, also on the 100% screen if there is one |

**The user may be writing in BloodNote on this PC.** So install into stand-in folders, like for check 63:
point `USERPROFILE` and `LOCALAPPDATA` at two scratch folders, with a Start menu folder in the first
(`AppData\Roaming\Microsoft\Windows\Start Menu\Programs`). Compare the real notes, settings and installed
copy before and after. Never close, replace or type in the user's own BloodNote:

| # | Do this | Expect |
|---|---|---|
| 66 | Run `tools\windows.ps1 install` | "BloodNote is in your Start menu", without an administrator prompt |
| 67 | Open BloodNote through the new Start menu entry | It has the icon, and no console window opens |
| 68 | Run `install` and `remove` while it is open | Both say to close BloodNote first, and change nothing |
| 69 | Close it and run `remove` | The entry and `%LOCALAPPDATA%\Programs\BloodNote` are gone. `Notes` and `%LOCALAPPDATA%\bloodnote` are untouched |

At the end, ask whether the user wants the new version. If so, ask them to close BloodNote, and run
`install` in a normal window.

Then a busy clipboard. Use a test program that opens the clipboard and keeps it open for a set time, and
press the keys in BloodNote meanwhile:

| # | Do this | Expect |
|---|---|---|
| 70 | Keep it open for 0.1 s, and press Ctrl+X, Ctrl+C or Ctrl+V | All three work, just a moment later |
| 71 | Keep it open for 2 s, and do the same | "Not cut", "Not copied" or "Not pasted" at the bottom. Ctrl+X leaves the text where it was |
| 72 | Press Ctrl+V with an empty clipboard | Nothing happens, without a message or a wait |
| 74 | Cut all of a 3 MB note, and paste it into a new one | The same text, to the letter |
| 75 | Paste it once more into that note | "Not pasted: the note would be over 4 MB", and the note is unchanged |
| 76 | Select all of that note, and paste again | The paste replaces it: the same text once, without a message |

Text without any letters on the clipboard says "Not pasted: the clipboard didn't give any text. Try again".
That is as it should be.

And the older keys for the clipboard:

| # | Do this | Expect |
|---|---|---|
| 80 | Select a word and press Ctrl+Insert, then Shift+Insert twice. Select a word, press Shift+Delete, then Shift+Insert. Press Shift+Delete with nothing selected | Copy, paste and cut, the same as Ctrl+C, Ctrl+V and Ctrl+X. With nothing selected it only deletes the next letter |
| 81 | In PowerShell, run `Set-Clipboard ('0123456789abcdef' * 589824)`, then paste | "Not pasted: the note would be over 4 MB", and the note stays as it was |

And the icon again:

| # | Do this | Expect |
|---|---|---|
| 73 | Move the window to a screen with other scaling, and back | The title bar's icon is sharp on both |
| 86 | Run `(Get-Item build\BloodNote.exe).VersionInfo \| Format-List FileDescription, ProductName, ProductVersion` | "BloodNote" twice, and the version from `package.blood` |

And the runtime, which a new Windows doesn't have:

| # | Do this | Expect |
|---|---|---|
| 77 | Start the app from `build`, and run `(Get-Process BloodNote).Modules \| Where-Object ModuleName -like 'vcruntime*'`. After `install` (check 66), do the same with the installed app | `vcruntime140.dll` comes from the app's own folder both times |

And the title bar, on Windows 11. Windows 10 keeps its own grey:

| # | Do this | Expect |
|---|---|---|
| 78 | Start the app in each theme, and press Ctrl+T a few times | The title bar has exactly the page's colour, with a quieter title. It changes together with the page. Note if another colour flashes at the start |
| 79 | Switch to another window and back, and point at the three buttons | The bar keeps its colour, and the title and buttons are easy to see in both themes |

And the two buttons in the bottom right corner:

| # | Do this | Expect |
|---|---|---|
| 82 | Click **?**, then **Aa**, then the page. Press F1 twice, and Ctrl+, twice | The keys, then the settings, then neither. The keys do the same |
| 83 | In the settings, go through all fonts, with the arrow keys and with clicks | Each one shows on the page at once, with bold headings. Nothing is cut off or overlaps |
| 84 | Change the size, spacing and width, then press Ctrl and +, − and 0 | The page follows, and the line with the cursor stays in view |
| 85 | Close the app and open it again | It looks the same, without another font flashing up first |

And the text and the mouse, which changed with Blood 0.0.24:

| # | Do this | Expect |
|---|---|---|
| 87 | Select a word, and right-click and middle-click somewhere else on the page. Then turn the wheel | The clicks do nothing, and the word stays selected. The page scrolls as far as in other programs |
| 88 | Look closely at the text in both themes, also while you scroll and with a panel open | Sharp, without coloured edges that you notice from where you sit |

And the Markdown inside a line, which is new. Paste this into a new note first:

```markdown
Some **bold**, *italic*, ***both***, ~~gone~~ and `code`, with a [link](https://example.com/?a=1&b=2).

- [ ] Milk
- [x] Eggs

---
```

| # | Do this | Expect |
|---|---|---|
| 89 | Look at it in both themes | Each word in its style, without its marks. Boxes instead of `[ ]` and `[x]`, and a line across the page |
| 90 | Click both boxes, then press Ctrl+Z twice | They change with each click, the cursor stays where it was, and undo brings them back |
| 91 | Put the cursor on a new line and press Ctrl+Enter, type a word, press Enter twice | A box, then a second one, then an empty line. No extra line appears |
| 92 | Select a word and press Ctrl+B, Ctrl+I, Ctrl+B, Ctrl+I | Bold, both, italic, plain again. No tab or other character appears |
| 93 | Hold Ctrl and click the link. Click it without Ctrl | The browser opens `https://example.com/?a=1&b=2`, in full. Without Ctrl only the cursor moves |
| 94 | Hold Ctrl and click a link to `file:///C:/Windows/System32/calc.exe` | A message at the bottom, and nothing opens |
| 95 | In the settings, go through all fonts again | Italic words are slanted in each font that has italics, such as Calibri, Consolas, Georgia and Segoe UI. Cascadia Mono has none |
| 96 | In a long note, press Ctrl+F and type a word that is there several times. Press Enter, Shift+Enter, then Escape | A bar at the top right with a count such as `1 of 4`. All matches are marked, and the page moves to the next one and back. After Escape the last one is still selected |
| 97 | Press Ctrl+F again, click into the page and type. Then press Ctrl+P, and Ctrl+N after another Ctrl+F | The typing goes into the page while the bar stays. Quick search and a new note put the bar away |
| 98 | Copy a web address from the browser, select a word and press Ctrl+V, then Ctrl+Z | `[word](address)`, and undo brings the word back. Without a selection, the address itself is pasted |
| 99 | Press Ctrl+P and search for a word that stands in bold in a note | The excerpt shows it without the stars |
| 100 | Press F1 at the usual window size | All keys down to Ctrl+Q are visible |
| 101 | Open the list, open a note further down and press Ctrl+Shift+P. Pin a second one, then write in a third | Both stay on top, set apart by a gap, each with a small pin before its name, in the order you pinned them. The third goes to the top of the loose notes |
| 102 | Change the first line of a pinned note, open another note, then close the app and start it again | The pin is on the note under its new name, also after the restart |
| 103 | Delete a pinned note with Ctrl+D and bring it back with Ctrl+Shift+D | It is pinned again, in its old place |
| 104 | Press Ctrl+Shift+W, then select a few words and press it again | The number of words and characters at the bottom, then those of the selection. They go away by themselves |
| 105 | In the scratch folder, make `Travel\Italy` and put a note in each of the two folders. Go back to the app and open the list | `Travel` stands above the loose notes, with an arrow before its name. A click opens it, and shows `Italy` and then its note, set in beside a thin line |
| 106 | Open the note in `Italy`, close `Travel`, then close the app and start it again | The bar is on `Travel` while it is closed. After the restart the same folders are open as before |
| 107 | With a note in `Travel` open, press Ctrl+Shift+N, write a line and press Ctrl+N. Look in the folder | The new file is in `Travel`. The next blank page is a loose note |
| 108 | Change the first line of a note in `Travel`, delete it with Ctrl+D and bring it back with Ctrl+Shift+D | The file is renamed in its folder, goes to `.trash\Travel`, and comes back to `Travel` |
| 109 | Press Ctrl+P and type the name of a folder and a word of a note in it | The note is found, with its folder beside the title |
| 110 | Put a photo and a PNG beside a note, and write `![a](photo.jpg)` and `![b](picture.png)` in it. Scroll, and press Page Down and Page Up | Both show below their lines, sharp and with round corners. Text above and below stays easy to edit |
| 111 | Replace the photo with another one in Explorer, then delete it, and go back to the app each time | The new photo shows, then a line that says there is no picture |
| 112 | Write `![c](con.png)` and `![d](//server/share/a.png)`, and watch the network meanwhile | Nothing shows below either line. No wait, and `Get-DnsClientCache` has no entry for `server`. Use a name never tried before, because Windows remembers the ones it could not find |
| 113 | Open the list, click the folder button above it, type `Trips/2027: spring` and press Enter. Type a letter, then look in the folder | A field for the name at the top of the folders. Then `Trips` is open in the list with `2027 spring` in it. The note stays open, and the letter goes into it |
| 114 | Point at a folder with notes and click its page button, then click the page button above the list | A folder's buttons only show under the pointer. The first page belongs to that folder, the second is a loose note |
| 115 | Click the folder button above the list, type `trips` and press Enter. Then try `con`, and a name that a file without `.md` has | A line says that there is a folder `Trips` already. `con` becomes `Folder con`. For the last one a line says that the name is taken, and the field stays open |
| 116 | Click the folder button, type a few letters, click before the first one and type another. Press Escape, then type | The letter goes where you clicked. Escape closes the field but not the list, and no folder is made. The typing goes into the note |
| 117 | Click a folder to open it, then type. Click the empty space below the titles, then type | The typing goes into the note both times |
| 118 | Point at an empty folder and click its bin. Put a hidden file in another empty one with `attrib +h`, and try that one too | The first is gone, also in Explorer. The other one stays, and a line says why |
| 119 | Scroll a long list | The titles go under the buttons, which stay in place and still work |
| 120 | Write `a **b c** d`, select only one of the stars, and press Ctrl+B. Try the same with Ctrl+Shift+X on `~~b c~~` | The style goes from the whole part, and the app stays open |
| 121 | Open a note with a picture, close the app and start it again | The picture shows at once |
| 122 | Copy the path of a picture file with a space and a bracket in its name, such as `my loaf (1).png`, and paste it. Then copy a screenshot and paste that | Both show below their lines. The second one is saved as `Pasted image` with the date and time |
| 123 | Cut and paste a few times quickly while a remote desktop or clipboard manager is running | Nothing is lost and nothing lands in the wrong place. If the clipboard stays busy, a line says so |
| 124 | Pin a note, open a folder in the list and close the app. Start `BloodNote.exe` once with another folder and once with a `.md` file in another folder, and write in both. Then start it as usual | Both open and save. The usual start has the same pin, open folder and last note as before |
| 125 | Start `BloodNote.exe` with the full path of a note in `Notes\Travel` | That note opens, and the list shows the usual notes |
| 126 | Press Ctrl+H, type a word that is in the note, press Tab and type another. Press Enter, then Ctrl+Enter, and click ‹ and › | Tab goes to the second field. One match is replaced, then the others. After a click you can type on in a field |
| 127 | Start the app twice, then close the second window. End the first one in Task Manager and start the app again | Only the second window says that another one has the folder open, and the message goes away. There is no message after Task Manager |
| 128 | With more than ten folders, press Ctrl+Shift+M in a note with a picture beside it. Hold ↓ past the last row, use the wheel, and press Enter | The list scrolls with the choice. The note is in the marked folder, and its picture still shows |
| 129 | Ctrl+click `https://example.com`, `[mail](mailto:me@example.com?subject=Hi)` and `![c](https://example.com/c.png)`, and press Ctrl+Shift+R | The browser and the mail program open with the full address, and Explorer opens the note's folder. The app stays open |
| 130 | Copy the text `//server/share/a.png` and paste it, and watch the network meanwhile | It is pasted as text without a wait, and `Get-DnsClientCache` has no entry for `server`. Use a name never tried before |
| 131 | Paste the path of a picture into a code block | The path stays as it is, and no file is copied to `Notes` |
| 132 | Press Ctrl+H, look for a word, and Ctrl+click a link to another note | The bar closes, and the other note is unchanged |
| 133 | Start the app twice. Pin a note in one window, change the theme in the other, and close them one after the other. Start again | Both the pin and the theme are there |
| 134 | Put a `.md` file into a folder with very many folders in it, such as your user folder, and start `BloodNote.exe` with it | It opens at once, and the list only has the notes beside it |
| 135 | Double-click a word in the lowest visible line of a long note | That word is selected, and the page doesn't move. Dragging down from there scrolls |
| 136 | Show the list, make the window so narrow that the list goes away, and close the app. Start it again, press Ctrl+\, click beside the list and type | It starts without the list over the page. The typing goes into the note |
| 137 | Point at a folder in a folder, click its folder button, type a name and press Enter. Without moving the mouse, click again and make a second one | The field stands inside that folder, below its name. Both folders are made there, and the open note stays open |
| 138 | Click a folder's folder button, scroll the list until the field is out of view, and type | The list goes back to the field, and it has every letter |
| 139 | Click a folder's pencil, change the name and press Enter. Try again with Escape | The field stands where the name was. Notes, pins and open folders are still there under the new name. Escape changes nothing |
| 140 | Make folders seven deep, and point at one with a long name | A thin line for each level. The long name is cut short, and makes room for the buttons while you point at it |
| 141 | In the note from check 89, click the bold word, then the link, then somewhere else | Fainter stars show around the word, then the whole address of the link, and go away again. The cursor is on the letter you clicked |
| 142 | Double-click the first and then the last letter of the bold word. Click three times | The word is selected each time, without the stars. Then the whole line |
| 143 | Go through that note with Right and then Left | Marks come and go on the way, the cursor never seems to stand still, and nothing jumps |
| 144 | Write a heading, a quote, a list and a code block, and click into each | `#` and `>` show only on the line with the cursor, bullets are dots, and the lines around the code show while the cursor is in it |
| 145 | Click a picture that stands on a line by itself, then another line | How it is written shows above it, and goes away again |
| 146 | Drag over a few words with marks, copy them and paste them into Notepad | Nothing moves until you let go. The marks between the ends are in the copy |
| 147 | In a browser, right-click a picture, copy it and paste it into a note | The picture and not its address, saved beside the note |
| 148 | In Explorer, copy two pictures and a text file, and paste them | Both pictures under their own names, a line for each, with the cursor in view. "1 of 3 files not pasted" at the bottom |
| 149 | Click a picture, press Ctrl+C and paste it into Paint. Use one that is partly see-through too | "Picture copied" at the bottom, and the picture in Paint, white where it was see-through |
| 150 | Paste it back into the same note, and then into a note in another folder | The same file again and no new one. In the other folder, a copy with the same name |
| 151 | Copy a photo of 12 megapixels or more from a note | "Picture copied" after two or three seconds at most |
| 152 | Copy a picture from a shared folder, such as `\\host.lan\Data`, and paste it | "Not pasted", and nothing is copied |
| 153 | Keep the clipboard open for 2 s, as in check 71, and press Ctrl+C on a picture, then do it again with Ctrl+V | "Not copied", and "Not pasted: the clipboard was busy" |
| 154 | Type `[[` and a part of another note's name, and press Enter. Type `[[Rome]]` in full, with a note called Rome | A list under the cursor, shorter with each letter. Both become links, like `[Rome](Rome.md)` |
| 155 | Type `[[`, use ↓, the wheel and the mouse in the list, then press Escape | The marked row moves and a click chooses. Escape only closes the list, and the text stays |
| 156 | Change the first line of a note that two others link to, and wait for it to be saved | "… is now …. Links in 2 other notes were changed to match". Ctrl+click on the links still opens it, and their words are the same |
| 157 | Move that note with Ctrl+Shift+M, then rename the folder | The links follow both times |
| 158 | Mark one of the two notes read-only, and change the name again | "Not changed:" and its name. The file stays as it was |

Then the installer. `tools/release-windows.sh` makes it on Linux, from `build\BloodNote.exe` and
`build\vcruntime140.dll`. Start it with the same stand-in folders as for check 66. The entry in the list of
installed apps is real even so, so finish with check 165:

| # | Do this | Expect |
|---|---|---|
| 159 | Open the installer, and look at each page, also on a screen with another scaling | Sharp text and picture, no administrator prompt, and nothing to decide but **Install** |
| 160 | Choose **Finish** with "Open BloodNote" ticked | BloodNote opens in front of the other windows |
| 161 | Look at the Start menu folder, and at **Installed apps** in the Windows settings | One BloodNote in each, with the icon. The second shows the version and the size |
| 162 | Run the installer of a newer version while BloodNote is open, and choose **Retry** before and after closing it | "BloodNote is open" until it is closed. Then it updates, and the notes and settings are the same |
| 163 | Run it with `/S` while BloodNote is open, and then again when it is closed | Exit code 2 and no change. Then exit code 0, and the new version is there |
| 164 | Put a file of your own into the program folder, and install over a copy from `tools\windows.ps1 install` | The update works, and your file is still there |
| 165 | Uninstall from the Windows settings, or with `Uninstall.exe` in the program folder | The program, the Start menu entry and the one in the list are gone. The notes, the settings and your file are there |
| 166 | Install again, and run `tools\windows.ps1 remove` | The entry in the list goes away too |

Then measure, with the app open and untouched:

- **Processor use when idle**, over 10 seconds, from `$app.CPU` before and after. Expect almost zero.
- **The same after moving the mouse over the page and stopping.** Blood has a bug that can keep it
  busy ([issue #2752](https://github.com/anomalyco/blood/issues/2752)). If it does, set
  `$env:BLOOD_UI_PREFER_WARP = "1"`, start the app again and compare.
- **Memory**, from `$app.WorkingSet64`. It is about 80 MB on Linux.

Already known, so no need to report: a console window opens beside the app (build with `-NoConsole`
to stop it), and the app freezes while its window is being dragged.

Close the app with Ctrl+Q when you finish. If it hangs, stop only the process you started:
`Stop-Process -Id $app.Id`.

## 4. Report

**This repository is public, and a report describes the user's PC.** So reports stay on this PC: Git
ignores `reports/`. Never commit or push one, and keep details about the PC out of commits, branches,
issues and this file.

Write `reports/windows.md`:

```markdown
# Windows report, <date>

**Result:** builds and runs / builds but ... / does not build
**Commit:** <git rev-parse --short HEAD>

## System
<doctor output, plus screen scaling>

## Build and test
<check, test and build: passed or failed, and how long each took>

## App checks
| # | Result | Notes |
|---|---|---|

## Measurements
<idle processor use, the same after moving the mouse, memory>

## Problems
<for each: what you did, what happened, and the full error text>

## Changes made
<anything you edited, and why>
```

Say plainly what you didn't test. Leave out user names, email addresses and personal folder paths.

Show the user the result, and list the problems in a few plain sentences without details about the PC.
The user can pass those on to the Linux side.

If you changed `tools\windows.ps1` or this file, ask the user before committing that. Keep the private
no-reply address: `git config user.email (git log -1 --format=%ae)`. Save screenshots in `reports/` too.
