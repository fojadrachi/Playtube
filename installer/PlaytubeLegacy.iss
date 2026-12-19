; Setup für Playtube Legacy (Inno Setup 6) – der letzte Build des alten Playtube, ohne Updater.
; Bauen über build-release.ps1 im Hauptordner, das setzt AppVersion und den Pfad zur .exe.
;
; Eigene AppId und eigener Ordner: Legacy kann neben dem neuen Playtube (3.x, aus playtube-onyx)
; installiert sein. Das 3.x-Setup entfernt nur das alte Playtube (AppId 87FBA502…), nicht Legacy.
; Das Protokoll playtube:// gehört jetzt Playtube 3.x und wird hier weder gesetzt noch gelöscht.

#ifndef AppVersion
  #define AppVersion "0.0.0"
#endif
#ifndef SourceExe
  #define SourceExe "..\target\release\playtube.exe"
#endif
#define AppName "Playtube Legacy"
#define AppExeName "Playtube Legacy.exe"

[Setup]
; NIEMALS ändern - identifiziert Playtube Legacy (bewusst NICHT die AppId des alten Playtube).
AppId={{16ED37CA-F7A0-40E0-8DD6-48A555241F1A}
AppName={#AppName}
AppVersion={#AppVersion}
AppVerName={#AppName} {#AppVersion}
AppPublisher=Fojadrachi
AppPublisherURL=https://github.com/fojadrachi/Playtube
AppSupportURL=https://github.com/fojadrachi/Playtube/issues
; Installation pro Nutzer, keine Adminrechte nötig
PrivilegesRequired=lowest
DefaultDirName={localappdata}\Programs\{#AppName}
DisableDirPage=auto
DisableProgramGroupPage=yes
; Willkommensseite mit dem großen Bild zeigen (bei stillen Updates wird sie übersprungen).
DisableWelcomePage=no
UsePreviousAppDir=yes
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
MinVersion=10.0
OutputDir=..\dist
OutputBaseFilename=Playtube-Legacy-Setup-{#AppVersion}
SetupIconFile=..\assets\icon.ico
UninstallDisplayIcon={app}\{#AppExeName}
UninstallDisplayName={#AppName}
WizardStyle=modern
; Eigene Bilder (installer\make-images.ps1) für 100 bis 200 % Anzeigeskalierung; Inno wählt das
; passende und skaliert es auf die Fläche.
WizardImageFile=wizard-100.bmp,wizard-125.bmp,wizard-150.bmp,wizard-175.bmp,wizard-200.bmp
WizardSmallImageFile=small-100.bmp,small-125.bmp,small-150.bmp,small-175.bmp,small-200.bmp
WizardImageStretch=yes
Compression=lzma2/max
SolidCompression=yes
; Prozesse beenden wir selbst (siehe [Code]): Playtube versteckt sich beim Schließen nur im Tray.
CloseApplications=force
RestartApplications=no
VersionInfoVersion={#AppVersion}
VersionInfoProductName={#AppName}

[Languages]
Name: "de"; MessagesFile: "compiler:Languages\German.isl"
Name: "en"; MessagesFile: "compiler:Default.isl"

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"; Flags: unchecked

[Files]
Source: "{#SourceExe}"; DestDir: "{app}"; DestName: "{#AppExeName}"; Flags: ignoreversion

[Icons]
Name: "{autoprograms}\{#AppName}"; Filename: "{app}\{#AppExeName}"
Name: "{autodesktop}\{#AppName}"; Filename: "{app}\{#AppExeName}"; Tasks: desktopicon

[Run]
Filename: "{app}\{#AppExeName}"; Description: "{cm:LaunchProgram,{#AppName}}"; Flags: nowait postinstall skipifsilent

[Code]
function PowerShellPath(): String;
begin
  Result := ExpandConstant('{sys}\WindowsPowerShell\v1.0\powershell.exe');
end;

procedure WaitForOldInstance();
var
  OldPid, ResultCode: Integer;
begin
  { Der Updater der alten Python-Version übergibt seine Prozess-ID (/WAITPID=...). }
  OldPid := StrToIntDef(ExpandConstant('{param:WAITPID|0}'), 0);
  if OldPid > 0 then
    Exec(PowerShellPath(),
         '-NoProfile -NonInteractive -WindowStyle Hidden -Command "Wait-Process -Id ' + IntToStr(OldPid) + ' -Timeout 20 -ErrorAction SilentlyContinue"',
         '', SW_HIDE, ewWaitUntilTerminated, ResultCode);
end;

procedure StopRunningPlaytube();
var
  ResultCode: Integer;
begin
  { Bewusst ohne "/T": das Setup kann ein Kindprozess von Playtube sein (Update aus der App). }
  Exec(ExpandConstant('{sys}\taskkill.exe'), '/F /IM "{#AppExeName}"', '', SW_HIDE, ewWaitUntilTerminated, ResultCode);
  Sleep(800);
end;

function PrepareToInstall(var NeedsRestart: Boolean): String;
begin
  WaitForOldInstance();
  StopRunningPlaytube();
  Result := '';
end;

function InitializeUninstall(): Boolean;
begin
  StopRunningPlaytube();
  { Autostart-Eintrag (Einstellungen › Allgemein › Mit Windows starten) entfernen. }
  RegDeleteValue(HKEY_CURRENT_USER, 'Software\Microsoft\Windows\CurrentVersion\Run', '{#AppName}');
  Result := True;
end;

procedure CurUninstallStepChanged(CurUninstallStep: TUninstallStep);
var
  DataDir: String;
begin
  if (CurUninstallStep = usPostUninstall) and (not UninstallSilent()) then
  begin
    { Datenordner wie beim alten Playtube (src/config.rs DATA_NAME) }
    DataDir := ExpandConstant('{userappdata}\Playtube');
    if DirExists(DataDir) then
      if MsgBox('Sollen auch die Einstellungen und der gespeicherte Login von {#AppName} gelöscht werden?'#13#10#13#10 + DataDir,
                mbConfirmation, MB_YESNO or MB_DEFBUTTON2) = IDYES then
        DelTree(DataDir, True, True, True);
  end;
end;
