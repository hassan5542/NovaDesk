; NovaDesk — Copyright (C) 2026 inukaasith. GPL-3.0, see LICENSE.
; NSIS hooks for electron-builder (installer/build.js). The installer runs elevated (per-machine),
; so it adds the same firewall rules the app's Fix button would (firewall.js), for every network
; profile so a standard account on a Public network never needs Fix; the uninstaller removes them. A helper (or our adb server) left running would lock its .exe, so it is stopped first.
; Stopped while it drove another computer, its pointer would stay blank (HideCursor.cs): the
; recovery reloads the user's cursors only if a transparent replacement remains.

!define CURSOR_RECOVERY_HELPER "${__FILEDIR__}\..\..\windows-helper\bin\macshare-winhelper.exe"
!macro RecoverCursor
  InitPluginsDir
  File /oname=$PLUGINSDIR\NovaDesk-CursorRecovery.exe "${CURSOR_RECOVERY_HELPER}"
  nsExec::Exec '"$PLUGINSDIR\NovaDesk-CursorRecovery.exe" --recover-cursor'
!macroend

!macro customInit
  nsExec::Exec 'taskkill /f /im macshare-winhelper.exe'
  nsExec::Exec 'taskkill /f /im macshare-winhelper-multi.exe'
  nsExec::Exec 'taskkill /f /im macshare-calls.exe'
  !insertmacro RecoverCursor
  nsExec::Exec '"$INSTDIR\resources\app\windows\vendor\adb\adb.exe" kill-server'
  !ifmacrodef fullKvmInit
    !insertmacro fullKvmInit
  !endif
!macroend

!macro customUnInit
  nsExec::Exec 'taskkill /f /im macshare-winhelper.exe'
  nsExec::Exec 'taskkill /f /im macshare-winhelper-multi.exe'
  nsExec::Exec 'taskkill /f /im macshare-calls.exe'
  !insertmacro RecoverCursor
  nsExec::Exec '"$INSTDIR\resources\app\windows\vendor\adb\adb.exe" kill-server'
!macroend

; In place of electron-builder's "NovaDesk is running, close it" check, before the old version's
; uninstaller and the file copy: a running NovaDesk is closed rather than asked about, and the old
; app folder goes, so every file is the new version's (none left over from earlier releases).
!macro customCheckAppRunning
  nsExec::Exec 'taskkill /f /t /im NovaDesk.exe'
  nsExec::Exec 'taskkill /f /im macshare-winhelper.exe'
  nsExec::Exec 'taskkill /f /im macshare-winhelper-multi.exe'
  nsExec::Exec 'taskkill /f /im macshare-calls.exe'
  ; Windows 11's first-level menu (shellmenu.js): Explorer's COM surrogate holds its DLL; removing
  ; the package lets it go (the app registers it again when it starts).
  nsExec::Exec 'powershell -NoProfile -NonInteractive -Command "Get-AppxPackage -Name NovaDesk.Shell | Remove-AppxPackage"'
  !insertmacro RecoverCursor
  Sleep 500
  RMDir /r "$INSTDIR\resources\app"
!macroend

!macro customInstall
  ; Renamed from MacShare: its rules (and its Program Files folder's exe) go.
  nsExec::Exec 'netsh advfirewall firewall delete rule name="MacShare"'
  nsExec::Exec 'netsh advfirewall firewall delete rule name="MacShare (TCP 47800)"'
  nsExec::Exec 'netsh advfirewall firewall delete rule name="NovaDesk" program="$INSTDIR\NovaDesk.exe"'
  nsExec::Exec 'netsh advfirewall firewall add rule name="NovaDesk" dir=in action=allow program="$INSTDIR\NovaDesk.exe" profile=any enable=yes'
  ; This PC also listens (PC ↔ PC host), so the port gets its own rule.
  nsExec::Exec 'netsh advfirewall firewall delete rule name="NovaDesk (TCP 47800)"'
  nsExec::Exec 'netsh advfirewall firewall add rule name="NovaDesk (TCP 47800)" dir=in action=allow protocol=TCP localport=47800 program="$INSTDIR\NovaDesk.exe" profile=any enable=yes'
  ; A phone: adb finds its wireless debugging over mDNS (phone-bridge.js).
  nsExec::Exec 'netsh advfirewall firewall delete rule name="NovaDesk (adb)"'
  nsExec::Exec 'netsh advfirewall firewall add rule name="NovaDesk (adb)" dir=in action=allow program="$INSTDIR\resources\app\windows\vendor\adb\adb.exe" profile=any enable=yes'
  ; The input lane in the helper (native/tdfast, Lane.cs): its UDP socket is the helper's.
  nsExec::Exec 'netsh advfirewall firewall delete rule name="NovaDesk (input lane)"'
  nsExec::Exec 'netsh advfirewall firewall add rule name="NovaDesk (input lane)" dir=in action=allow protocol=UDP program="$INSTDIR\resources\app\windows-helper\bin\macshare-winhelper.exe" profile=any enable=yes'
  ; The phone as a drive goes through Windows' WebDAV client (phonedrive.js), which refuses files
  ; over 50 MB unless this says otherwise: 4 GB, its maximum (read when WebClient next starts).
  nsExec::Exec 'reg add HKLM\SYSTEM\CurrentControlSet\Services\WebClient\Parameters /v FileSizeLimitInBytes /t REG_DWORD /d 4294967295 /f'
  ; Calls on this PC (callaudio.js): Windows adds the calls' sparse package (an identity for
  ; macshare-calls.exe) only when it trusts its certificate, self-signed: trusted for app packages
  ; only (TrustedPeople, not a root). The app registers the package per user when Calls needs it.
  IfFileExists "$INSTDIR\resources\app\windows-helper\bin\novadesk-calls.cer" 0 +2
  nsExec::Exec 'certutil -f -addstore TrustedPeople "$INSTDIR\resources\app\windows-helper\bin\novadesk-calls.cer"'
  !ifmacrodef fullKvmInstall
    !insertmacro fullKvmInstall
  !endif
!macroend

!macro customUnInstall
  ; Camera › Virtual camera (vcam.js): the camera and its media source, but not on an update (the
  ; new version keeps them, so it needs no administrator prompt again).
  ${ifNot} ${isUpdated}
    nsExec::Exec '"$INSTDIR\resources\app\windows-helper\bin\novadesk-vcam.exe" remove'
    nsExec::Exec 'cmd /c for %f in ("%ProgramData%\NovaDesk\vcam\novadesk-vcam-*.dll") do "%SystemRoot%\System32\regsvr32.exe" /u /s "%f"'
    ; $APPDATA for all users: ProgramData
    SetShellVarContext all
    RMDir /r "$APPDATA\NovaDesk\vcam"
  ${endIf}
  ; Calls on this PC: its package (this user's) and its certificate.
  nsExec::Exec 'powershell -NoProfile -NonInteractive -Command "Get-AppxPackage -Name NovaDesk.Calls | Remove-AppxPackage"'
  ; Windows 11's first-level menu (shellmenu.js): its package and what the app wrote for it.
  nsExec::Exec 'powershell -NoProfile -NonInteractive -Command "Get-AppxPackage -Name NovaDesk.Shell | Remove-AppxPackage"'
  DeleteRegKey HKCU "Software\NovaDesk\ShellMenu"
  nsExec::Exec 'certutil -delstore TrustedPeople NovaDesk'
  nsExec::Exec 'netsh advfirewall firewall delete rule name="NovaDesk" program="$INSTDIR\NovaDesk.exe"'
  nsExec::Exec 'netsh advfirewall firewall delete rule name="NovaDesk (TCP 47800)"'
  nsExec::Exec 'netsh advfirewall firewall delete rule name="NovaDesk (adb)"'
  nsExec::Exec 'netsh advfirewall firewall delete rule name="NovaDesk (input lane)"'
  ; The pinned Mac apps' Start menu folder is per user (the app makes it in Roaming).
  SetShellVarContext current
  RMDir /r "$APPDATA\Microsoft\Windows\Start Menu\Programs\NovaDesk Apps"
  RMDir /r "$APPDATA\Microsoft\Windows\Start Menu\Programs\MacShare Apps"
  ; Explorer › Send to › "<peer> (NovaDesk)" (sendto.js).
  Delete "$APPDATA\Microsoft\Windows\SendTo\* (NovaDesk).lnk"
  Delete "$APPDATA\Microsoft\Windows\SendTo\* (MacShare).lnk"
  ; Explorer's right-click › NovaDesk (explorer.js) and the novadesk: links (a toast's Copy)
  DeleteRegKey HKCU "Software\Classes\*\shell\NovaDesk"
  DeleteRegKey HKCU "Software\Classes\Directory\shell\NovaDesk"
  DeleteRegKey HKCU "Software\Classes\Directory\Background\shell\NovaDesk"
  DeleteRegKey HKCU "Software\Classes\novadesk"
  SetShellVarContext all
  !ifmacrodef fullKvmUnInstall
    !insertmacro fullKvmUnInstall
  !endif
!macroend
