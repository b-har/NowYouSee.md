unit Nys.Settings;

{ App settings. Plain Pascal on purpose: no VCL, no LCL, no inline variables,
  so a later Lazarus shell can use this unit as it stands.

  The file is %APPDATA%\NowYouSee\settings.json.
  theme, zoom, the main window's restored bounds and state, whether the
  outline is shown, and the files opened most recently. }

interface

type
  TNysThemeKind = (tkLight, tkDark);

const
  MaxRecent = 12;

type
  TNysRecent = array of string;

  TNysSettings = record
    Theme: TNysThemeKind;
    ZoomPercent: Integer;
    ShowOutline: Boolean;
    { most recent first }
    Recent: TNysRecent;
    HasWindow: Boolean;
    WindowLeft: Integer;
    WindowTop: Integer;
    WindowWidth: Integer;
    WindowHeight: Integer;
    WindowMaximized: Boolean;
  end;

function SettingsFilePath: string;
function TryLoadSettings(out Settings: TNysSettings): Boolean;
procedure SaveSettings(const Settings: TNysSettings);
function DefaultSettings: TNysSettings;
{ Puts Path at the front of the recent files, once. }
procedure NoteRecent(var Settings: TNysSettings; const Path: string);
function ThemeName(Kind: TNysThemeKind): string;

implementation

uses
  System.SysUtils,
  System.Classes;

function ClampZoom(Value: Integer): Integer;
begin
  if Value < 50 then
    Result := 50
  else if Value > 200 then
    Result := 200
  else
    Result := Value;
end;

function DefaultSettings: TNysSettings;
begin
  Result.Theme := tkLight;
  Result.ZoomPercent := 100;
  Result.ShowOutline := False;
  Result.Recent := nil;
  Result.HasWindow := False;
  Result.WindowLeft := 0;
  Result.WindowTop := 0;
  Result.WindowWidth := 0;
  Result.WindowHeight := 0;
  Result.WindowMaximized := False;
end;

function WindowStateName(Maximized: Boolean): string;
begin
  if Maximized then
    Result := 'maximized'
  else
    Result := 'normal';
end;

function ThemeName(Kind: TNysThemeKind): string;
begin
  if Kind = tkDark then
    Result := 'dark'
  else
    Result := 'light';
end;

function SettingsFilePath: string;
var
  Root: string;
begin
  Root := GetEnvironmentVariable('APPDATA');
  if Root = '' then
    Root := GetEnvironmentVariable('TEMP');
  Result := IncludeTrailingPathDelimiter(Root) + 'NowYouSee' + PathDelim +
    'settings.json';
end;

function QuotedValue(const Json, Key: string): string;
var
  Marker: string;
  P, I: Integer;
begin
  Result := '';
  Marker := '"' + Key + '"';
  P := Pos(Marker, Json);
  if P = 0 then
    Exit;
  I := P + Length(Marker);
  while (I <= Length(Json)) and (Json[I] <> '"') do
    Inc(I);
  if I > Length(Json) then
    Exit;
  Inc(I);
  P := I;
  while (I <= Length(Json)) and (Json[I] <> '"') do
    Inc(I);
  Result := Copy(Json, P, I - P);
end;

function NumberValue(const Json, Key: string; Fallback: Integer): Integer;
var
  Marker: string;
  P, I: Integer;
  Digits: string;
begin
  Result := Fallback;
  Marker := '"' + Key + '"';
  P := Pos(Marker, Json);
  if P = 0 then
    Exit;
  I := P + Length(Marker);
  while (I <= Length(Json)) and not CharInSet(Json[I], ['0'..'9', '-']) do
    Inc(I);
  if I > Length(Json) then
    Exit;
  Digits := '';
  if Json[I] = '-' then
  begin
    Digits := '-';
    Inc(I);
  end;
  while (I <= Length(Json)) and CharInSet(Json[I], ['0'..'9']) do
  begin
    Digits := Digits + Json[I];
    Inc(I);
  end;
  if (Digits = '') or (Digits = '-') then
    Exit;
  Result := StrToIntDef(Digits, Fallback);
end;

procedure NoteRecent(var Settings: TNysSettings; const Path: string);
var
  Old: TNysRecent;
  I, N: Integer;
begin
  if Path = '' then
    Exit;
  Old := Settings.Recent;
  SetLength(Settings.Recent, Length(Old) + 1);
  Settings.Recent[0] := Path;
  N := 1;
  for I := 0 to High(Old) do
    if (N < MaxRecent) and not SameText(Old[I], Path) then
    begin
      Settings.Recent[N] := Old[I];
      Inc(N);
    end;
  SetLength(Settings.Recent, N);
end;

{ "key": ["a", "b"]  ->  a, b.  \\ and \" are the only escapes written. }
procedure StringList(const Json, Key: string; var Items: TNysSettings);
var
  P, I, N: Integer;
  Item: string;
begin
  Items.Recent := nil;
  P := Pos('"' + Key + '"', Json);
  if P = 0 then
    Exit;
  I := P + Length(Key) + 2;
  while (I <= Length(Json)) and (Json[I] <> '[') do
    Inc(I);
  Inc(I);
  N := 0;
  while (I <= Length(Json)) and (Json[I] <> ']') do
  begin
    if Json[I] = '"' then
    begin
      Inc(I);
      Item := '';
      while (I <= Length(Json)) and (Json[I] <> '"') do
      begin
        if (Json[I] = '\') and (I < Length(Json)) then
          Inc(I);
        Item := Item + Json[I];
        Inc(I);
      end;
      if (Item <> '') and (N < MaxRecent) then
      begin
        SetLength(Items.Recent, N + 1);
        Items.Recent[N] := Item;
        Inc(N);
      end;
    end;
    Inc(I);
  end;
end;

function JsonText(const S: string): string;
begin
  Result := '"' + StringReplace(StringReplace(S, '\', '\\', [rfReplaceAll]), '"', '\"', [rfReplaceAll]) + '"';
end;

function TryLoadSettings(out Settings: TNysSettings): Boolean;
var
  List: TStringList;
  Json, Name: string;
begin
  Settings := DefaultSettings;
  Result := FileExists(SettingsFilePath);
  if not Result then
    Exit;
  List := TStringList.Create;
  try
    try
      List.LoadFromFile(SettingsFilePath, TEncoding.UTF8);
    except
      Result := False;
      Exit;
    end;
    Json := List.Text;
  finally
    List.Free;
  end;
  Name := LowerCase(QuotedValue(Json, 'theme'));
  if Name = 'dark' then
    Settings.Theme := tkDark
  else if Name = 'light' then
    Settings.Theme := tkLight;
  Settings.ZoomPercent := ClampZoom(NumberValue(Json, 'zoom', Settings.ZoomPercent));
  Settings.ShowOutline := NumberValue(Json, 'outline', 0) <> 0;
  StringList(Json, 'recent', Settings);
  if (Pos('"windowWidth"', Json) > 0) and (Pos('"windowHeight"', Json) > 0) then
  begin
    Settings.WindowLeft := NumberValue(Json, 'windowLeft', 0);
    Settings.WindowTop := NumberValue(Json, 'windowTop', 0);
    Settings.WindowWidth := NumberValue(Json, 'windowWidth', 0);
    Settings.WindowHeight := NumberValue(Json, 'windowHeight', 0);
    Settings.WindowMaximized := LowerCase(QuotedValue(Json, 'windowState')) = 'maximized';
    Settings.HasWindow := (Settings.WindowWidth >= 480) and (Settings.WindowHeight >= 320);
  end;
end;

procedure SaveSettings(const Settings: TNysSettings);
var
  List: TStringList;
  Path, Body: string;
  I: Integer;
begin
  Path := SettingsFilePath;
  ForceDirectories(ExtractFilePath(Path));
  Body :=
    '{' + sLineBreak +
    '  "theme": "' + ThemeName(Settings.Theme) + '",' + sLineBreak +
    '  "zoom": ' + IntToStr(ClampZoom(Settings.ZoomPercent)) + ',' + sLineBreak +
    '  "outline": ' + IntToStr(Ord(Settings.ShowOutline)) + ',' + sLineBreak +
    '  "recent": [';
  for I := 0 to High(Settings.Recent) do
  begin
    if I > 0 then
      Body := Body + ',';
    Body := Body + sLineBreak + '    ' + JsonText(Settings.Recent[I]);
  end;
  if Length(Settings.Recent) > 0 then
    Body := Body + sLineBreak + '  ';
  Body := Body + ']';
  if Settings.HasWindow then
    Body := Body + ',' + sLineBreak +
      '  "windowLeft": ' + IntToStr(Settings.WindowLeft) + ',' + sLineBreak +
      '  "windowTop": ' + IntToStr(Settings.WindowTop) + ',' + sLineBreak +
      '  "windowWidth": ' + IntToStr(Settings.WindowWidth) + ',' + sLineBreak +
      '  "windowHeight": ' + IntToStr(Settings.WindowHeight) + ',' + sLineBreak +
      '  "windowState": "' + WindowStateName(Settings.WindowMaximized) + '"';
  Body := Body + sLineBreak + '}' + sLineBreak;
  List := TStringList.Create;
  try
    List.Text := Body;
    List.SaveToFile(Path, TEncoding.UTF8);
  finally
    List.Free;
  end;
end;

end.
