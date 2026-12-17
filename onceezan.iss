; Önce Ezan kurulumu. Yönetici istemez, kullanıcının klasörüne kurar.

#define AppVersion "1.0.0"

[Setup]
AppId={{B7E2A1C4-9D55-4F18-8C6A-3E1F0A7B2D44}
AppName=Önce Ezan
AppVersion={#AppVersion}
AppPublisher=Önce Ezan
DefaultDirName={localappdata}\OnceEzan
DisableProgramGroupPage=yes
DisableDirPage=yes
PrivilegesRequired=lowest
OutputDir=dist
OutputBaseFilename=onceezan_setup
SetupIconFile=onceezan.ico
UninstallDisplayIcon={app}\OnceEzan.exe
UninstallDisplayName=Önce Ezan
Compression=lzma2/ultra64
SolidCompression=yes
WizardStyle=modern
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
CloseApplications=yes
RestartApplications=no
AppMutex=Local\OnceEzan.Mutex

[Languages]
Name: "turkish"; MessagesFile: "compiler:Languages\Turkish.isl"

[Files]
Source: "build\paket\OnceEzan\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs; Excludes: "kurulum.bat"

[Icons]
Name: "{autoprograms}\Önce Ezan"; Filename: "{app}\OnceEzan.exe"

[Run]
Filename: "{app}\OnceEzan.exe"; Description: "Önce Ezan'ı aç"; Flags: nowait postinstall skipifsilent
