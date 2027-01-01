; The installer for Windows. tools/release-windows.sh builds it, with everything it needs in one folder.
;
; It installs for one person, so Windows doesn't ask for an administrator, and always into the same folder,
; which `tools\windows.ps1 install` uses too. Nothing in here touches the notes or the settings.

Unicode true
SetCompressor /SOLID lzma
ManifestDPIAware true
RequestExecutionLevel user
AllowSkipFiles off

!include MUI2.nsh
!include LogicLib.nsh
!include WinVer.nsh
!include x64.nsh

!define HOME "$LOCALAPPDATA\Programs\BloodNote"
!define KEY "Software\Microsoft\Windows\CurrentVersion\Uninstall\BloodNote"
!define WEB "https://github.com/akimess/BloodNote"

Name "BloodNote"
OutFile "BloodNote-setup.exe"
BrandingText " "
InstallDir "${HOME}"

VIProductVersion "${NUMBERS}"
VIAddVersionKey ProductName "BloodNote"
VIAddVersionKey FileDescription "Installs BloodNote"
VIAddVersionKey ProductVersion "${VERSION}"
VIAddVersionKey FileVersion "${VERSION}"
VIAddVersionKey LegalCopyright "MIT License"

!define MUI_ICON "bloodnote.ico"
!define MUI_UNICON "bloodnote.ico"
!define MUI_WELCOMEFINISHPAGE_BITMAP "wizard.bmp"

!define MUI_WELCOMEPAGE_TITLE "BloodNote ${VERSION}"
!define MUI_WELCOMEPAGE_TEXT "This puts BloodNote in your Start menu, or updates it. It installs for you alone and needs no administrator.$\r$\n$\r$\nYour notes are plain .md files in the Notes folder in your home folder. Installing, updating and removing BloodNote leave them as they are."
!define MUI_PAGE_CUSTOMFUNCTION_LEAVE CheckClosed
!insertmacro MUI_PAGE_WELCOME
!insertmacro MUI_PAGE_INSTFILES

!define MUI_FINISHPAGE_TITLE "BloodNote is in your Start menu"
!define MUI_FINISHPAGE_TEXT "To update, run the installer of a newer version. To take BloodNote away, use Installed apps in the Windows settings. Your notes stay either way."
!define MUI_FINISHPAGE_RUN ""
!define MUI_FINISHPAGE_RUN_FUNCTION OpenApp
!define MUI_FINISHPAGE_RUN_TEXT "Open BloodNote"
!insertmacro MUI_PAGE_FINISH

!define MUI_UNCONFIRMPAGE_TEXT_TOP "This takes BloodNote away. Your notes, in the Notes folder in your home folder, and your settings stay."
!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES

!insertmacro MUI_LANGUAGE "English"

; Windows lets nobody replace or delete a program that is running. So this waits until it is closed, and
; never closes it: there may be unsaved text in it.
!macro CHECK_CLOSED un
Function ${un}CheckClosed
  again:
  IfFileExists "$INSTDIR\BloodNote.exe" 0 closed
  ClearErrors
  FileOpen $0 "$INSTDIR\BloodNote.exe" a
  IfErrors open
  FileClose $0
  Goto closed
  open:
  MessageBox MB_RETRYCANCEL|MB_ICONEXCLAMATION "BloodNote is open. Close it, and then choose Retry." /SD IDCANCEL IDRETRY again
  SetErrorLevel 2
  Abort
  closed:
FunctionEnd
!macroend
!insertmacro CHECK_CLOSED ""
!insertmacro CHECK_CLOSED "un."

Function .onInit
  ${IfNot} ${RunningX64}
  ${OrIfNot} ${AtLeastWin10}
    MessageBox MB_OK|MB_ICONSTOP "BloodNote needs 64-bit Windows 10 or 11." /SD IDOK
    SetErrorLevel 2
    Abort
  ${EndIf}
  ; Whatever the command line says: folders in here are deleted, so they have to be BloodNote's own.
  StrCpy $INSTDIR "${HOME}"
FunctionEnd

; Stays until the app's window is there, for five seconds at most. If this closed first, Windows would bring
; another program to the front, and the app would open behind that.
Function OpenApp
  Exec '"$INSTDIR\BloodNote.exe"'
  ${For} $1 1 50
    Sleep 100
    FindWindow $0 "BloodUiWindowClass"
    ${If} $0 <> 0
      System::Call "user32::IsWindowVisible(p r0) i .r0"
      ${If} $0 <> 0
        ${Break}
      ${EndIf}
    ${EndIf}
  ${Next}
FunctionEnd

Function un.onInit
  StrCpy $INSTDIR "${HOME}"
FunctionEnd

Section
  Call CheckClosed
  ; An older version may have had other files in these.
  RMDir /r "$INSTDIR\fonts"
  RMDir /r "$INSTDIR\licences"
  SetOutPath "$INSTDIR\fonts"
  File "files/fonts/*"
  SetOutPath "$INSTDIR\licences"
  File "files/licences/*"
  ; The shortcut starts the app in the folder that is set last.
  SetOutPath "$INSTDIR"
  File "files/vcruntime140.dll"
  File "files/BloodNote.exe"
  WriteUninstaller "$INSTDIR\Uninstall.exe"
  CreateShortcut "$SMPROGRAMS\BloodNote.lnk" "$INSTDIR\BloodNote.exe" "" "$INSTDIR\BloodNote.exe" 0 SW_SHOWNORMAL "" "Write notes in plain Markdown"

  WriteRegStr HKCU "${KEY}" DisplayName "BloodNote"
  WriteRegStr HKCU "${KEY}" DisplayVersion "${VERSION}"
  WriteRegStr HKCU "${KEY}" DisplayIcon "$INSTDIR\BloodNote.exe,0"
  WriteRegStr HKCU "${KEY}" Publisher "Akim Essen"
  WriteRegStr HKCU "${KEY}" URLInfoAbout "${WEB}"
  WriteRegStr HKCU "${KEY}" URLUpdateInfo "${WEB}/releases/latest"
  WriteRegStr HKCU "${KEY}" InstallLocation "$INSTDIR"
  WriteRegStr HKCU "${KEY}" UninstallString '"$INSTDIR\Uninstall.exe"'
  WriteRegStr HKCU "${KEY}" QuietUninstallString '"$INSTDIR\Uninstall.exe" /S'
  WriteRegDWORD HKCU "${KEY}" EstimatedSize ${KILOBYTES}
  WriteRegDWORD HKCU "${KEY}" NoModify 1
  WriteRegDWORD HKCU "${KEY}" NoRepair 1
SectionEnd

Section Uninstall
  Call un.CheckClosed
  Delete "$INSTDIR\BloodNote.exe"
  Delete "$INSTDIR\vcruntime140.dll"
  RMDir /r "$INSTDIR\fonts"
  RMDir /r "$INSTDIR\licences"
  Delete "$INSTDIR\Uninstall.exe"
  ; Only if nobody has put anything else there.
  RMDir "$INSTDIR"
  Delete "$SMPROGRAMS\BloodNote.lnk"
  DeleteRegKey HKCU "${KEY}"
SectionEnd
