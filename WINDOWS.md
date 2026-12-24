# BloodNote on Windows: instructions for Claude

BloodNote is developed on Linux. Your job is to build it on this Windows PC, test it, and report what
happens. A failure is a useful result, not a mistake on your side.

What is known so far:

- It built, passed its tests and ran well on Windows 11 on 24 December 2026, with Clang 21.1.8 and
  Windows SDK 10.0.26100. `reports/windows.md` has the details. Compare your results with it, then
  replace it with your own.
- Not tried yet: Windows 10, other graphics cards, a PC without the Visual C++ runtime, and
  Chinese, Japanese or Korean input.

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

Needs 64-bit Windows 10 or 11 and a processor with AVX2 (roughly 2013 or newer). See what is already
there:

```powershell
powershell -ExecutionPolicy Bypass -File tools\windows.ps1 doctor
```

Install only what it lists as missing, after asking the user:

```powershell
# Clang and lld-link
winget install LLVM.LLVM --version 21.1.8

# Microsoft's C++ tools and Windows SDK (several GB)
winget install Microsoft.VisualStudio.2022.BuildTools --override "--wait --passive --add Microsoft.VisualStudio.Workload.VCTools --includeRecommended"

# Blood 0.0.22 (no administrator rights needed)
Invoke-WebRequest https://raw.githubusercontent.com/anomalyco/blood/v0.0.22/tools/install/install.ps1 -OutFile "$env:TEMP\install-blood.ps1"
powershell -ExecutionPolicy Bypass -File "$env:TEMP\install-blood.ps1" -Version 0.0.22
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
| Build | `powershell -ExecutionPolicy Bypass -File tools\windows.ps1 build` | `build\bloodnote.exe` exists |

If a step fails, save the full output and still try the next one: the app may build even if the tests
don't. Common causes:

| Error mentions | Meaning |
|---|---|
| `outside package root` | The C++ tools weren't loaded. Check `doctor`. |
| `inline assembly keyword ... is not allowed` | This Clang and SDK pair trips a Blood safety check ([issue #214](https://github.com/anomalyco/blood/issues/214)). Try Clang 21.1.8. Don't work around the check. |
| `unresolved external` or `machine type` | Probably 32-bit libraries. Look at `$env:LIB`. |
| `VCRUNTIME140.dll` when starting the app | The Visual C++ runtime is missing ([issue #1470](https://github.com/anomalyco/blood/issues/1470)). |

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
| 9 | Look at `日本 👋` in BloodNote | Real characters. They show as empty boxes on Linux |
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
| 22 | Hold the file open with `[IO.File]::Open($path, 'Open', 'Read', 'None')`, then type | A red "Not saved" line. The X button doesn't close the app the first time |
| 23 | Release the file and wait 6 seconds | The text is saved, and the red line goes away |
| 24 | Close the app, change a note's line endings to CRLF, open it and add a line | Every line still ends in CRLF |

Then measure, with the app open and untouched:

- **Processor use when idle**, over 10 seconds, from `$app.CPU` before and after. Expect almost zero.
- **The same after moving the mouse over the page and stopping.** Blood has a bug that can keep it
  busy ([issue #2752](https://github.com/anomalyco/blood/issues/2752)). If it does, set
  `$env:BLOOD_UI_PREFER_WARP = "1"`, start the app again and compare.
- **Memory**, from `$app.WorkingSet64`. It is about 80 MB on Linux.

Already known, so no need to report: a console window opens beside the app (build with `-NoConsole`
to stop it), the `.exe` shows Blood's name in its properties, and the app freezes while its window is
being dragged.

Close the app with Ctrl+Q when you finish. If it hangs, stop only the process you started:
`Stop-Process -Id $app.Id`.

## 4. Report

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

Say plainly what you didn't test. Leave out user names, email addresses and personal folder paths,
because this repository may become public.

Show the user the result. If they agree, put the report on its own branch so the Linux side can read
it:

```powershell
git switch -c windows-report
git config user.email (git log -1 --format=%ae)   # keep the private no-reply address
git add reports/windows.md
git commit -m "Add Windows test report"
git push -u origin windows-report
```

Add `tools\windows.ps1` or this file to the commit if you changed them. Include a screenshot only if
it shows a problem, saved in `reports/`.
