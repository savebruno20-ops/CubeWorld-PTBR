Unicode true
!include "MUI2.nsh"
!include "x64.nsh"
!include "nsDialogs.nsh"
!define REG "Software\Microsoft\Windows\CurrentVersion\Uninstall\CubeWorldPTBR1"
!define UN "Desinstalar-CubeWorld-PTBR.exe"
Name "Cube World PT-BR • Steam"
OutFile "dist/CubeWorld-PTBR-1.1.3-RC1.exe"
RequestExecutionLevel admin
InstallDir "$PROGRAMFILES32\Steam\steamapps\common\Cube World"
SetCompressor /SOLID lzma
Var restore
Var radio
Var box
!define MUI_PAGE_CUSTOMFUNCTION_LEAVE checkGame
!insertmacro MUI_PAGE_DIRECTORY
Page custom options leaveOptions
!insertmacro MUI_PAGE_INSTFILES
!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES
!insertmacro MUI_LANGUAGE "PortugueseBR"
Function .onInit
 ${IfNot} ${RunningX64}
 MessageBox MB_OK "Requer Windows de 64 bits."
 Abort
 ${EndIf}
 ReadRegStr $0 HKLM "${REG}" "InstallLocation"
 IfFileExists "$0\cubeworld.exe" found
 ReadRegStr $0 HKCU "Software\Valve\Steam" "SteamPath"
 StrCpy $0 "$0\steamapps\common\Cube World"
 IfFileExists "$0\cubeworld.exe" found done
 found:
 StrCpy $INSTDIR "$0"
 done:
FunctionEnd
Function checkGame
 IfFileExists "$INSTDIR\cubeworld.exe" ok
 MessageBox MB_OK "Selecione a pasta que contém cubeworld.exe."
 Abort
 ok:
FunctionEnd
Function credits
 ExecShell "open" "$EXEDIR\Creditos.txt"
FunctionEnd
Function options
 !insertmacro MUI_HEADER_TEXT "Tradução PT-BR" "Steam 1.0.0-1 • Feche o jogo antes de continuar."
 nsDialogs::Create 1018
 Pop $box
 ${NSD_CreateRadioButton} 0 5u 100% 16u "Instalar ou atualizar a tradução"
 Pop $0
 ${NSD_Check} $0
 ${NSD_CreateLabel} 0 27u 100% 36u "O instalador cria um backup. O carregador ativa apenas a tradução. Outros mods ficam inativos. Abra o jogo pela Steam."
 Pop $0
 ${NSD_CreateRadioButton} 0 69u 100% 16u "Desinstalar e restaurar os arquivos anteriores"
 Pop $radio
 IfFileExists "$INSTDIR\CubeWorld-PTBR-Backup-1\original.txt" +2
 EnableWindow $radio 0
 ${NSD_CreateButton} 0 105u 110u 18u "Créditos e licenças"
 Pop $0
 ${NSD_OnClick} $0 credits
 nsDialogs::Show
FunctionEnd
Function leaveOptions
 ${NSD_GetState} $radio $0
 StrCpy $restore ""
 StrCmp $0 "1" 0 +2
 StrCpy $restore "-Restore"
FunctionEnd
!macro Run
 InitPluginsDir
 SetOutPath "$PLUGINSDIR"
 File "install.ps1"
 nsExec::ExecToStack /TIMEOUT=120000 '"$SYSDIR\WindowsPowerShell\v1.0\powershell.exe" -NoLogo -NoProfile -NonInteractive -ExecutionPolicy RemoteSigned -File "$PLUGINSDIR\install.ps1" -Game "$INSTDIR" $restore'
 Pop $0
 Pop $1
 StrCmp $0 "0" ok
 MessageBox MB_ICONSTOP "Operação interrompida ($0). $1"
 Abort
 ok:
 DetailPrint "$1"
!macroend
!macro Cleanup
 DeleteRegKey HKLM "${REG}"
 Delete "$INSTDIR\${UN}"
!macroend
Section
 InitPluginsDir
 StrCmp $restore "-Restore" run
 SetOutPath "$PLUGINSDIR\payload"
 File /r "dist/payload/*"
 run:
 !insertmacro Run
 StrCmp $restore "-Restore" remove
 ClearErrors
 WriteUninstaller "$INSTDIR\${UN}"
 WriteRegStr HKLM "${REG}" "DisplayName" "Cube World PT-BR"
 WriteRegStr HKLM "${REG}" "InstallLocation" "$INSTDIR"
 WriteRegStr HKLM "${REG}" "DisplayVersion" "1.1.3-RC1"
 WriteRegStr HKLM "${REG}" "UninstallString" '"$INSTDIR\${UN}"'
 WriteRegDWORD HKLM "${REG}" "NoModify" 1
 WriteRegDWORD HKLM "${REG}" "NoRepair" 1
 IfErrors 0 done
 MessageBox MB_ICONEXCLAMATION "Falha no registro. Para restaurar, abra este instalador novamente."
 Goto done
 remove:
 !insertmacro Cleanup
 done:
SectionEnd
Section "Uninstall"
 StrCpy $restore "-Restore"
 !insertmacro Run
 !insertmacro Cleanup
SectionEnd
