!macro customWelcomePage
  !define MUI_BGCOLOR "080C19"
  !define MUI_TEXTCOLOR "F1EEFF"
  !define MUI_WELCOMEPAGE_TITLE "Welcome to Night"
  !define MUI_WELCOMEPAGE_TEXT "Your Minecraft worlds, all in one place.$\r$\n$\r$\nChoose where to install Night Launcher, then continue through setup."
  !define MUI_BUTTONTEXT_NEXT "Continue"
  !insertmacro MUI_PAGE_WELCOME
!macroend

!macro customInit
  # Keep an existing per-user install path during updates and reinstalls.
  ${If} $hasPerUserInstallation != "1"
    StrCpy $INSTDIR "$APPDATA\.night\Night Launcher"
  ${EndIf}
!macroend

!macro customFinishPage
  !define MUI_FINISHPAGE_RUN
  !define MUI_FINISHPAGE_RUN_FUNCTION "NightRunApp"
  !define MUI_FINISHPAGE_RUN_TEXT "Run Night Launcher"
  !define MUI_FINISHPAGE_SHOWREADME
  !define MUI_FINISHPAGE_SHOWREADME_FUNCTION "NightAddStartMenuShortcut"
  !define MUI_FINISHPAGE_SHOWREADME_TEXT "Add Night to the Start menu"
  !define MUI_PAGE_CUSTOMFUNCTION_SHOW "NightFinishPageShow"
  !insertmacro MUI_PAGE_FINISH

  Function NightFinishPageShow
    # NSIS/themed checkboxes can ignore MUI_TEXTCOLOR, so set their foreground explicitly.
    System::Call 'UXTHEME::SetWindowTheme(p$mui.FinishPage.Run,w" ",w" ")'
    System::Call 'UXTHEME::SetWindowTheme(p$mui.FinishPage.ShowReadme,w" ",w" ")'
    SetCtlColors $mui.FinishPage.Run "FFFFFF" "080C19"
    SetCtlColors $mui.FinishPage.ShowReadme "FFFFFF" "080C19"
  FunctionEnd

  Function NightRunApp
    ${if} ${isUpdated}
      StrCpy $1 "--updated"
    ${else}
      StrCpy $1 ""
    ${endif}
    ${StdUtils.ExecShellAsUser} $0 "$launchLink" "open" "$1"
  FunctionEnd

  Function NightAddStartMenuShortcut
    CreateDirectory "$SMPROGRAMS\Night Launcher"
    CreateShortCut "$SMPROGRAMS\Night Launcher\Night Launcher.lnk" "$INSTDIR\Night Launcher.exe" "" "$INSTDIR\Night Launcher.exe" 0
  FunctionEnd
!macroend

!macro customInstall
  # Remove shortcuts created by earlier Eclipse installer versions.
  Delete "$DESKTOP\Eclipse Launcher.lnk"
  Delete "$SMPROGRAMS\Eclipse Launcher\Eclipse Launcher.lnk"
  RMDir "$SMPROGRAMS\Eclipse Launcher"
!macroend

!macro customUnInstall
  Delete "$SMPROGRAMS\Night Launcher\Night Launcher.lnk"
  RMDir "$SMPROGRAMS\Night Launcher"
  Delete "$SMPROGRAMS\Eclipse Launcher\Eclipse Launcher.lnk"
  RMDir "$SMPROGRAMS\Eclipse Launcher"
!macroend
