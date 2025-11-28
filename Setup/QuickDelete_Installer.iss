; Inno Setup script for QuickDelete
; Tested with Inno Setup 6.x

#define MyAppName        "QuickDelete"
#define MyAppVersion     "1.0.0"
#define MyAppPublisher   "labControl"
#define MyAppURL         "https://lab-control.com/quickdelete"
#define MyAppExeName     "QuickDelete.exe"

[Setup]
AppId={{D4C1F6D9-CE8D-4A5E-9F4E-5F3B5B2C7A11}    ; generate a new GUID for your app
AppName={#MyAppName}
AppVersion={#MyAppVersion}
AppPublisher={#MyAppPublisher}
AppPublisherURL={#MyAppURL}
DefaultDirName={autopf}\{#MyAppName}
DisableDirPage=no
DisableProgramGroupPage=yes
OutputBaseFilename=QuickDelete-Setup-{#MyAppVersion}
Compression=lzma2
SolidCompression=yes
ArchitecturesInstallIn64BitMode=x64compatible
PrivilegesRequired=admin
WizardStyle=modern
UninstallDisplayIcon={app}\{#MyAppExeName}
SetupLogging=yes

[Languages]
Name: "en"; MessagesFile: "compiler:Default.isl"

[Tasks]
; Context menu choices
Name: "ctx_recycle";   Description: "Add context menu: Quick delete (Recycle Bin) for files and folders"; Flags: unchecked
Name: "ctx_permanent"; Description: "Add context menu: Quick delete (Permanent) for files and folders"; Flags: unchecked
Name: "ctx_background"; Description: "Add context menu: Quick delete this folder (right-click folder background)"; Flags: unchecked
Name: "ctx_extended";  Description: "Show the context menus only on Shift+Right-Click"; Flags: unchecked

[Files]
; === Put your compiled app here ===
; If self-contained publish, include all files from publish folder:
; Source: "publish\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs
; --- OR if it's a single EXE ---
Source: "..\QuickDelete\bin\Release\net8.0-windows\{#MyAppName}.*"; DestDir: "{app}"; Flags: ignoreversion

[Icons]
; Optional shortcuts (commented out)
; Name: "{autoprograms}\{#MyAppName}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"

[Run]
; (Optional) Launch a simple readme or notepad at the end
; Filename: "{cmd}"; Parameters: "/C echo Installed {#MyAppName}. & pause"; Flags: nowait postinstall skipifsilent

; --------------------
; Explorer context menus
; --------------------
[Registry]
; --- Recycle Bin delete: FILES ---
Root: HKCR; Subkey: "*\shell\QuickDeleteRecycle"; ValueType: string; ValueName: ""; ValueData: "Quick delete (Recycle Bin)"; Tasks: ctx_recycle
Root: HKCR; Subkey: "*\shell\QuickDeleteRecycle"; ValueType: string; ValueName: "Icon"; ValueData: "{app}\{#MyAppExeName}"; Tasks: ctx_recycle
Root: HKCR; Subkey: "*\shell\QuickDeleteRecycle\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#MyAppExeName}"" ""%1"" --silent"; Tasks: ctx_recycle
; Show only on Shift-right-click
Root: HKCR; Subkey: "*\shell\QuickDeleteRecycle"; ValueType: string; ValueName: "Extended"; ValueData: ""; Tasks: ctx_recycle and ctx_extended

; --- Recycle Bin delete: FOLDERS ---
Root: HKCR; Subkey: "Directory\shell\QuickDeleteRecycle"; ValueType: string; ValueName: ""; ValueData: "Quick delete (Recycle Bin)"; Tasks: ctx_recycle
Root: HKCR; Subkey: "Directory\shell\QuickDeleteRecycle"; ValueType: string; ValueName: "Icon"; ValueData: "{app}\{#MyAppExeName}"; Tasks: ctx_recycle
Root: HKCR; Subkey: "Directory\shell\QuickDeleteRecycle\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#MyAppExeName}"" ""%1"" --silent"; Tasks: ctx_recycle
Root: HKCR; Subkey: "Directory\shell\QuickDeleteRecycle"; ValueType: string; ValueName: "Extended"; ValueData: ""; Tasks: ctx_recycle and ctx_extended

; --- Permanent delete: FILES ---
Root: HKCR; Subkey: "*\shell\QuickDeletePermanent"; ValueType: string; ValueName: ""; ValueData: "Quick delete (Permanent)"; Tasks: ctx_permanent
Root: HKCR; Subkey: "*\shell\QuickDeletePermanent"; ValueType: string; ValueName: "Icon"; ValueData: "{app}\{#MyAppExeName}"; Tasks: ctx_permanent
Root: HKCR; Subkey: "*\shell\QuickDeletePermanent\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#MyAppExeName}"" ""%1"" --silent --permanent"; Tasks: ctx_permanent
Root: HKCR; Subkey: "*\shell\QuickDeletePermanent"; ValueType: string; ValueName: "Extended"; ValueData: ""; Tasks: ctx_permanent and ctx_extended

; --- Permanent delete: FOLDERS ---
Root: HKCR; Subkey: "Directory\shell\QuickDeletePermanent"; ValueType: string; ValueName: ""; ValueData: "Quick delete (Permanent)"; Tasks: ctx_permanent
Root: HKCR; Subkey: "Directory\shell\QuickDeletePermanent"; ValueType: string; ValueName: "Icon"; ValueData: "{app}\{#MyAppExeName}"; Tasks: ctx_permanent
Root: HKCR; Subkey: "Directory\shell\QuickDeletePermanent\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#MyAppExeName}"" ""%1"" --silent --permanent"; Tasks: ctx_permanent
Root: HKCR; Subkey: "Directory\shell\QuickDeletePermanent"; ValueType: string; ValueName: "Extended"; ValueData: ""; Tasks: ctx_permanent and ctx_extended

; --- Folder background (acts on the current folder path via %V) ---
Root: HKCR; Subkey: "Directory\Background\shell\QuickDeleteHere"; ValueType: string; ValueName: ""; ValueData: "Quick delete this folder"; Tasks: ctx_background
Root: HKCR; Subkey: "Directory\Background\shell\QuickDeleteHere"; ValueType: string; ValueName: "Icon"; ValueData: "{app}\{#MyAppExeName}"; Tasks: ctx_background
Root: HKCR; Subkey: "Directory\Background\shell\QuickDeleteHere\command"; ValueType: string; ValueName: ""; ValueData: """{app}\{#MyAppExeName}"" ""%V"" --silent"; Tasks: ctx_background
Root: HKCR; Subkey: "Directory\Background\shell\QuickDeleteHere"; ValueType: string; ValueName: "Extended"; ValueData: ""; Tasks: ctx_background and ctx_extended

[UninstallDelete]
; Nothing special needed for the registry keys: Inno removes them automatically
; If you want to also delete a log file created by the app, add it here, e.g.:
; Type: files; Name: "{localappdata}\{#MyAppName}\delete.log"

[Code]
function InitializeSetup(): Boolean;
begin
  { Optionally: warn if not running on NT 10+ (Windows 10/11) }
  Result := True;
end;

procedure CurStepChanged(CurStep: TSetupStep);
begin
  { You could add checks here — e.g., verify the EXE exists if you ship a bare script }
end;
