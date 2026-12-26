# Builds, tests and installs BloodNote on Windows. From the repository folder, in a normal PowerShell window:
#
#   powershell -ExecutionPolicy Bypass -File tools\windows.ps1 doctor   # is everything installed?
#   powershell -ExecutionPolicy Bypass -File tools\windows.ps1 check    # does the code compile?
#   powershell -ExecutionPolicy Bypass -File tools\windows.ps1 test     # run the tests
#   powershell -ExecutionPolicy Bypass -File tools\windows.ps1 build    # make build\BloodNote.exe
#   powershell -ExecutionPolicy Bypass -File tools\windows.ps1 install  # build, and add it to the Start menu
#   powershell -ExecutionPolicy Bypass -File tools\windows.ps1 remove   # take it away; notes and settings stay
#
# Add -NoConsole to build to stop a console window opening beside the app. Install always does that.
# It installs for you alone, so Windows doesn't ask for an administrator.
#
# Blood only accepts Microsoft's headers when the developer environment is loaded, and the usual
# "Developer PowerShell" shortcut loads 32-bit tools. This script loads the 64-bit ones itself.
param(
    [ValidateSet('doctor', 'check', 'test', 'build', 'install', 'remove')]
    [string]$Task = 'build',
    [switch]$NoConsole
)

$ErrorActionPreference = 'Stop'
Set-Location (Split-Path -Parent $PSScriptRoot)

function Add-ToPath([string]$Dir) {
    if (Test-Path $Dir) { $env:PATH = $Dir + ';' + $env:PATH }
}

function Import-Msvc {
    if ($env:VSCMD_ARG_TGT_ARCH -eq 'x64' -and $env:VCToolsInstallDir) { return }
    $vswhere = "${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer\vswhere.exe"
    if (-not (Test-Path $vswhere)) { throw 'Visual Studio Build Tools are missing. See Setup in WINDOWS.md.' }
    $vs = & $vswhere -latest -products '*' -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath | Select-Object -First 1
    if (-not $vs) { throw 'Visual Studio is installed without the C++ tools. See Setup in WINDOWS.md.' }
    $bat = "$vs\Common7\Tools\VsDevCmd.bat"
    & $env:ComSpec /s /c "`"$bat`" -no_logo -arch=x64 -host_arch=x64 && set" | ForEach-Object {
        $name, $value = $_ -split '=', 2
        if ($name -and $null -ne $value) { Set-Item -LiteralPath "env:$name" -Value $value }
    }
    if ($env:VSCMD_ARG_TGT_ARCH -ne 'x64' -or -not $env:VCToolsInstallDir) {
        throw 'Could not load the 64-bit C++ tools. Use a normal PowerShell window, not a Developer one.'
    }
}

function Show-Tool([string]$Name) {
    $found = Get-Command $Name -ErrorAction SilentlyContinue | Select-Object -First 1
    if (-not $found) { Write-Output "${Name}: MISSING"; return }
    $version = & $found.Source --version | Select-Object -First 1
    Write-Output "${Name}: $version ($($found.Source))"
}

# Puts the pictures from an .ico file into a program, as its icon number 1. Blood has no setting for
# this yet (anomalyco/blood#1162).
function Add-Icon([string]$Program, [string]$Icon) {
    if (-not ('ProgramIcon' -as [type])) {
        Add-Type -TypeDefinition @'
using System;
using System.ComponentModel;
using System.IO;
using System.Runtime.InteropServices;

public static class ProgramIcon {
    [DllImport("kernel32.dll", CharSet = CharSet.Unicode, ExactSpelling = true, SetLastError = true)]
    static extern IntPtr BeginUpdateResourceW(string file, bool deleteExisting);
    [DllImport("kernel32.dll", ExactSpelling = true, SetLastError = true)]
    static extern bool UpdateResourceW(IntPtr update, IntPtr type, IntPtr name, ushort language, byte[] data, int size);
    [DllImport("kernel32.dll", ExactSpelling = true, SetLastError = true)]
    static extern bool EndUpdateResourceW(IntPtr update, bool discard);

    static void Check(bool done) { if (!done) throw new Win32Exception(Marshal.GetLastWin32Error()); }

    static void Put(IntPtr update, int type, int name, byte[] data) {
        Check(UpdateResourceW(update, (IntPtr)type, (IntPtr)name, 0x409, data, data.Length));
    }

    public static void Set(string program, string icon) {
        byte[] file = File.ReadAllBytes(icon);
        IntPtr update = BeginUpdateResourceW(program, false);
        Check(update != IntPtr.Zero);
        try {
            // A program lists its pictures like an .ico file does, but by number instead of by position.
            MemoryStream list = new MemoryStream();
            list.Write(file, 0, 6);
            for (int i = 0; i < BitConverter.ToUInt16(file, 4); i++) {
                int entry = 6 + 16 * i;
                byte[] picture = new byte[BitConverter.ToInt32(file, entry + 8)];
                Array.Copy(file, BitConverter.ToInt32(file, entry + 12), picture, 0, picture.Length);
                Put(update, 3, i + 1, picture);
                list.Write(file, entry, 12);
                list.Write(BitConverter.GetBytes((ushort)(i + 1)), 0, 2);
            }
            Put(update, 14, 1, list.ToArray());
        } catch {
            EndUpdateResourceW(update, true);
            throw;
        }
        Check(EndUpdateResourceW(update, false));
    }
}
'@
    }
    # Windows wants full paths here: it doesn't know PowerShell's current folder.
    $Program = (Resolve-Path -LiteralPath $Program).ProviderPath
    $Icon = (Resolve-Path -LiteralPath $Icon).ProviderPath
    # Virus scanners like to open a new program just when it is being changed, so try a few times.
    for ($try = 1; ; $try++) {
        try { [ProgramIcon]::Set($Program, $Icon); return } catch {
            if ($try -eq 5) { throw "Could not add the icon to ${Program}: $($_.Exception.GetBaseException().Message)" }
            Start-Sleep -Milliseconds 400
        }
    }
}

# A new Windows doesn't have this file from Microsoft's C++ runtime, and BloodNote doesn't start without it.
# Microsoft lets programs bring it along, and its C++ tools have a copy for that.
function Add-Runtime([string]$Dir) {
    $file = $null
    if ($env:VCToolsRedistDir) {
        $file = Get-ChildItem (Join-Path $env:VCToolsRedistDir 'x64\Microsoft.VC*.CRT\vcruntime140.dll') -ErrorAction SilentlyContinue | Select-Object -First 1
    }
    if (-not $file) { throw "The C++ tools don't have vcruntime140.dll, which BloodNote needs beside it. Repair them in the Visual Studio Installer." }
    Copy-Item -LiteralPath $file.FullName $Dir -Force
}

$Installed = Join-Path $env:LOCALAPPDATA 'Programs\BloodNote'

function Get-StartMenuEntry {
    $programs = [Environment]::GetFolderPath('Programs')
    if (-not $programs) { throw "Windows doesn't say where this user's Start menu is." }
    Join-Path $programs 'BloodNote.lnk'
}

# Windows doesn't let anyone change a program while it runs.
function Assert-Closed {
    $program = "$Installed\BloodNote.exe"
    if (-not (Test-Path -LiteralPath $program)) { return }
    try { [IO.File]::Open($program, 'Open', 'ReadWrite', 'None').Dispose() } catch {
        throw 'BloodNote is open. Close it, and then run this again.'
    }
}

function Install-App {
    $link = Get-StartMenuEntry
    New-Item -ItemType Directory -Force "$Installed\fonts" | Out-Null
    Copy-Item 'build\BloodNote.exe' "$Installed\BloodNote.exe" -Force
    Copy-Item 'build\vcruntime140.dll' $Installed -Force
    Copy-Item 'build\fonts\*' "$Installed\fonts" -Force
    $entry = (New-Object -ComObject WScript.Shell).CreateShortcut($link)
    $entry.TargetPath = "$Installed\BloodNote.exe"
    $entry.WorkingDirectory = $Installed
    $entry.IconLocation = "$Installed\BloodNote.exe,0"
    $entry.Description = 'Write notes in plain Markdown'
    $entry.Save()
    Write-Output 'BloodNote is in your Start menu.'
}

function Remove-App {
    $link = Get-StartMenuEntry
    if (Test-Path -LiteralPath $Installed) { Remove-Item -LiteralPath $Installed -Recurse -Force }
    if (Test-Path -LiteralPath $link) { Remove-Item -LiteralPath $link -Force }
    Write-Output 'BloodNote is removed. Your notes and settings are still there.'
}

Add-ToPath "$env:ProgramFiles\LLVM\bin"
Add-ToPath "$env:LOCALAPPDATA\Programs\Blood\bin"

if ($Task -eq 'doctor') {
    Write-Output "Windows: $([Environment]::OSVersion.Version)"
    try { Write-Output "Graphics: $((Get-CimInstance Win32_VideoController).Name -join ', ')" } catch { Write-Output 'Graphics: unknown' }
    Show-Tool 'blood'
    Show-Tool 'clang'
    Show-Tool 'lld-link'
    try {
        Import-Msvc
        Write-Output "C++ tools: $env:VCToolsVersion, Windows SDK $env:WindowsSDKVersion"
    } catch {
        Write-Output "C++ tools: MISSING. $_"
    }
    exit 0
}

if ($Task -in 'install', 'remove') { Assert-Closed }
if ($Task -eq 'remove') { Remove-App; exit 0 }

if (-not (Get-Command blood -ErrorAction SilentlyContinue)) { throw 'Blood is missing. See Setup in WINDOWS.md.' }
Import-Msvc

# Blood doesn't download missing packages by itself. Once they are here, this takes under a second.
blood pkg fetch
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

switch ($Task) {
    'check' { blood check }
    'test' { blood test }
    { $_ -in 'build', 'install' } {
        New-Item -ItemType Directory -Force 'build\fonts' | Out-Null
        # Windows shows this file name as the program's name, for example in Task Manager.
        blood build -o 'build\BloodNote.exe'
        if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
        Copy-Item 'assets\fonts\*' 'build\fonts' -Force
        Add-Runtime 'build'
        if ($NoConsole -or $Task -eq 'install') {
            editbin /NOLOGO /SUBSYSTEM:WINDOWS 'build\BloodNote.exe'
            if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
        }
        Add-Icon 'build\BloodNote.exe' 'assets\icon\bloodnote.ico'
        if ($Task -eq 'install') { Install-App }
    }
}
exit $LASTEXITCODE
