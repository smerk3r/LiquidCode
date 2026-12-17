#define AppName "LiquidCode"
#define AppVersion "1.0.0"
#define AppPublisher "LiquidCode"
#define AppExeName "liquidcode.exe"

[Setup]
AppId={{A6C6D13D-0B31-4A42-8D5A-0C4C1D0B9A11}
AppName={#AppName}
AppVersion={#AppVersion}
AppPublisher={#AppPublisher}
DefaultDirName={localappdata}\Programs\LiquidCode
DefaultGroupName=LiquidCode
UninstallDisplayIcon={app}\{#AppExeName}
OutputDir=output
OutputBaseFilename=LiquidCode-Setup
Compression=lzma
SolidCompression=yes
WizardStyle=modern
PrivilegesRequired=lowest
ArchitecturesInstallIn64BitMode=x64

[Files]
Source: "..\build\windows\x64\runner\Release\*"; DestDir: "{app}"; Flags: recursesubdirs ignoreversion

[Icons]
Name: "{autodesktop}\LiquidCode"; Filename: "{app}\{#AppExeName}"
Name: "{group}\LiquidCode"; Filename: "{app}\{#AppExeName}"

[Run]
Filename: "{app}\{#AppExeName}"; Description: "Launch LiquidCode"; Flags: postinstall nowait skipifsilent
