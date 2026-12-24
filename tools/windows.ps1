# Builds and tests BloodNote on Windows. From the repository folder, in a normal PowerShell window:
#
#   powershell -ExecutionPolicy Bypass -File tools\windows.ps1 doctor   # is everything installed?
#   powershell -ExecutionPolicy Bypass -File tools\windows.ps1 check    # does the code compile?
#   powershell -ExecutionPolicy Bypass -File tools\windows.ps1 test     # run the tests
#   powershell -ExecutionPolicy Bypass -File tools\windows.ps1 build    # make build\bloodnote.exe
#
# Add -NoConsole to build to stop a console window opening beside the app.
#
# Blood only accepts Microsoft's headers when the developer environment is loaded, and the usual
# "Developer PowerShell" shortcut loads 32-bit tools. This script loads the 64-bit ones itself.
param(
    [ValidateSet('doctor', 'check', 'test', 'build')]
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

if (-not (Get-Command blood -ErrorAction SilentlyContinue)) { throw 'Blood is missing. See Setup in WINDOWS.md.' }
Import-Msvc

# Blood doesn't download missing packages by itself. Once they are here, this takes under a second.
blood pkg fetch
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

switch ($Task) {
    'check' { blood check }
    'test' { blood test }
    'build' {
        New-Item -ItemType Directory -Force 'build\fonts' | Out-Null
        blood build -o 'build\bloodnote.exe'
        if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
        Copy-Item 'assets\fonts\*' 'build\fonts' -Force
        if ($NoConsole) { editbin /NOLOGO /SUBSYSTEM:WINDOWS 'build\bloodnote.exe' }
    }
}
exit $LASTEXITCODE
