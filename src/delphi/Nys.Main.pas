unit Nys.Main;

{ Delphi shell. The toolbars, their buttons, the host, and the status panel
  are on the form. SynEdit and TEdgeBrowser are created at runtime.

  The buttons are TSpeedButton. Nys.Chrome, listed after Vcl.Buttons, draws
  them. The colors come from the palette in that unit. }

interface

uses
  Winapi.Windows,
  Winapi.Messages,
  Winapi.WebView2,
  System.SysUtils,
  System.Classes,
  Vcl.Graphics,
  Vcl.Controls,
  Vcl.Forms,
  Vcl.Dialogs,
  Vcl.ExtCtrls,
  Vcl.StdCtrls,
  Vcl.Buttons,
  Vcl.ComCtrls,
  Vcl.Menus,
  Vcl.Edge,
  SynEdit,
  SynEditTypes,
  Nys.Settings,
  Nys.Document,
  Nys.Highlighter,
  Nys.Render,
  Nys.Chrome;

const
  AppName = 'NowYouSee.md';

type
  TMainForm = class(TForm)
    Bar: TPanel;
    BtnView: TSpeedButton;
    BtnEdit: TSpeedButton;
    BtnSplit: TSpeedButton;
    BtnBack: TSpeedButton;
    BtnForward: TSpeedButton;
    BtnRecent: TSpeedButton;
    BtnOutline: TSpeedButton;
    BtnNew: TSpeedButton;
    BtnOpen: TSpeedButton;
    BtnSave: TSpeedButton;
    BtnPdf: TSpeedButton;
    BtnZoomOut: TSpeedButton;
    BtnZoom: TSpeedButton;
    BtnHelp: TSpeedButton;
    BtnZoomIn: TSpeedButton;
    BtnTheme: TSpeedButton;
    BtnClose: TSpeedButton;
    EditBar: TPanel;
    BtnH1: TSpeedButton;
    BtnH2: TSpeedButton;
    BtnH3: TSpeedButton;
    BtnBold: TSpeedButton;
    BtnItalic: TSpeedButton;
    BtnStrike: TSpeedButton;
    BtnCode: TSpeedButton;
    BtnLink: TSpeedButton;
    BtnImage: TSpeedButton;
    BtnQuote: TSpeedButton;
    BtnList: TSpeedButton;
    BtnNumber: TSpeedButton;
    BtnTask: TSpeedButton;
    BtnFence: TSpeedButton;
    BtnTable: TSpeedButton;
    BtnRule: TSpeedButton;
    BtnUndo: TSpeedButton;
    BtnRedo: TSpeedButton;
    FindBar: TPanel;
    FindFrame: TPanel;
    FindFill: TPanel;
    EdFind: TEdit;
    BtnFindPrev: TSpeedButton;
    BtnFindNext: TSpeedButton;
    BtnFindCase: TSpeedButton;
    ReplaceFrame: TPanel;
    ReplaceFill: TPanel;
    EdReplace: TEdit;
    BtnReplace: TSpeedButton;
    BtnReplaceAll: TSpeedButton;
    LblFind: TLabel;
    BtnFindClose: TSpeedButton;
    StatusFrame: TPanel;
    StatusPanel: TPanel;
    LblPath: TLabel;
    LblState: TLabel;
    LblEnc: TLabel;
    LblPos: TLabel;
    Host: TPanel;
    FailLabel: TLabel;
    OpenDialog: TOpenDialog;
    SaveDialog: TSaveDialog;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure FormResize(Sender: TObject);
    procedure FormCloseQuery(Sender: TObject; var CanClose: Boolean);
    procedure ViewClick(Sender: TObject);
    procedure EditClick(Sender: TObject);
    procedure SplitClick(Sender: TObject);
    procedure BackClick(Sender: TObject);
    procedure ForwardClick(Sender: TObject);
    procedure RecentClick(Sender: TObject);
    procedure OutlineClick(Sender: TObject);
    procedure OpenClick(Sender: TObject);
    procedure SaveClick(Sender: TObject);
    procedure PdfClick(Sender: TObject);
    procedure ThemeClick(Sender: TObject);
    procedure ZoomOutClick(Sender: TObject);
    procedure ZoomInClick(Sender: TObject);
    procedure ZoomResetClick(Sender: TObject);
    procedure HelpClick(Sender: TObject);
    procedure CloseClick(Sender: TObject);
    procedure FormatClick(Sender: TObject);
    procedure UndoClick(Sender: TObject);
    procedure RedoClick(Sender: TObject);
    procedure NewClick(Sender: TObject);
    procedure FindNextClick(Sender: TObject);
    procedure FindPrevClick(Sender: TObject);
    procedure ReplaceClick(Sender: TObject);
    procedure ReplaceAllClick(Sender: TObject);
    procedure FindCloseClick(Sender: TObject);
    procedure FindChange(Sender: TObject);
    procedure FindKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure FindKeyPress(Sender: TObject; var Key: Char);
  private
    FView: TEdgeBrowser;
    FEditor: TSynEdit;
    FHighlighter: TNysMarkdownSyn;
    FDoc: TNysDocument;
    FSettings: TNysSettings;
    { FEditing: the editor is showing, alone (Edit) or beside the page
      (Split, FSplit as well). Neither: View. }
    FEditing: Boolean;
    FSplit: Boolean;
    FSplitter: TSplitter;
    FSplitRatio: Double;
    FInLayout: Boolean;
    { the page as it is in the browser: for which file and theme it was
      loaded, and whether it has finished loading }
    FPageKey: string;
    FPageReady: Boolean;
    FNavigating: Boolean;
    FKeepViewPlace: Boolean;
    { the first line the page shows, as the page last reported it }
    FViewTop: Integer;
    { redraws the page, and the outline, a moment after the last key }
    FLive: TTimer;
    FLiveSince: Cardinal;
    FPdfDest: string;
    FPdfTemp: string;
    FPdfBusy: Boolean;
    FPdfAfterNav: Boolean;
    FPdfWatch: TTimer;
    FQuietRefresh: Boolean;
    FSync: TTimer;
    FOutline: TListBox;
    FHeadings: TNysHeadings;
    { the files visited, for Back and Forward. Objects hold the line each
      was left at. }
    FHistory: TStringList;
    FHistPos: Integer;
    FRecentMenu: TPopupMenu;
    FLoading: Boolean;
    FWebReady: Boolean;
    FWebFailed: Boolean;
    FRendered: string;
    FPreviewFile: string;
    FPreviewUrl: string;
    FDeleteAfterNav: string;
    FPreviewSeq: Integer;
    FCaretLine: Integer;
    FCaretCol: Integer;
    FTopLine: Integer;
    FPendingScroll: Integer;
    FToken: Integer;
    FPalette: TNysPalette;
    FNormalBounds: TRect;
    FWasMaximized: Boolean;
    FTrackBounds: Boolean;
    { the file on disk as last read or written, and the watch for changes }
    FWatch: TTimer;
    FDiskTime: TDateTime;
    FDiskSize: Int64;
    FSeenTime: TDateTime;
    FSeenSize: Int64;
    FSeenCount: Integer;
    FChecking: Boolean;
    FForceReload: Boolean;
    FFindOpen: Boolean;
    FPaintHeld: Integer;
    function IsDirty(Exact: Boolean = True): Boolean;
    procedure MarkClean;
    procedure NewFile;
    procedure OpenFind;
    procedure CloseFind;
    procedure DoFind(Backwards: Boolean);
    function FindOptions: TSynSearchOptions;
    procedure SelectionEnds(out First, Last: TBufferCoord);
    procedure ToggleInlineMark(const Mark: string);
    procedure InsertBlock(const Body: string; SelectSecondLine: Boolean);
    procedure NoteDiskState;
    procedure WatchTick(Sender: TObject);
    function ReloadFromDisk: Boolean;
    procedure CreateViewAndEditor;
    procedure ApplySavedWindow;
    procedure CaptureWindowSettings;
    procedure PersistSettings;
    procedure ApplyChrome;
    procedure AssignIcons;
    procedure ApplyEditorColors;
    procedure ShowMode;
    procedure LayoutHost;
    procedure HostResize(Sender: TObject);
    procedure SplitterMoved(Sender: TObject);
    procedure LiveTick(Sender: TObject);
    procedure ScheduleLive;
    procedure SyncTick(Sender: TObject);
    procedure SyncTarget(out Line: Integer; out AtEnd: Boolean);
    procedure SyncPreview(Line: Integer; AtEnd: Boolean);
    procedure PostBody(const Html: string; Line: Integer; AtEnd: Boolean);
    procedure WebMessage(Sender: TCustomEdgeBrowser; Args: TWebMessageReceivedEventArgs);
    procedure UpdateOutline;
    procedure MarkOutlinePlace;
    procedure OutlineItemClick(Sender: TObject);
    procedure OutlineDraw(Control: TWinControl; Index: Integer; Rect: TRect; State: TOwnerDrawState);
    procedure ToggleOutline;
    procedure OpenFile(const Path: string);
    function InHistory: Boolean;
    procedure LeavePlace;
    procedure GoHistory(Delta: Integer);
    procedure UpdateNavButtons;
    procedure RecentItemClick(Sender: TObject);
    procedure RecentClearClick(Sender: TObject);
    procedure ShowGuide;
    procedure HoldPaint;
    procedure PaintBarTo(Panel: TPanel; DC: HDC; X, Y: Integer);
    procedure PaintUnderView;
    procedure PaintUnderPage;
    procedure ReleasePaint;
    procedure UpdateStatus;
    procedure ShowCaretPos;
    procedure EditorChanged(Sender: TObject);
    procedure EditorStatus(Sender: TObject; Changes: TSynStatusChanges);
    procedure WebViewCreated(Sender: TCustomEdgeBrowser; AResult: HRESULT);
    procedure WebNavCompleted(Sender: TCustomEdgeBrowser; IsSuccess: Boolean;
      WebErrorStatus: COREWEBVIEW2_WEB_ERROR_STATUS);
    procedure WebNavStarting(Sender: TCustomEdgeBrowser; Args: TNavigationStartingEventArgs);
    procedure WebZoomChanged(Sender: TCustomEdgeBrowser; AZoomFactor: Double);
    procedure ShowEditor;
    procedure BeginEdit(Split: Boolean);
    procedure BeginView;
    procedure RefreshView;
    procedure ScrollPreviewTo(Line: Integer);
    procedure SetZoom(Percent: Integer; Persist: Boolean);
    procedure LoadFile(const Path: string; KeepPlace: Boolean = False; AtLine: Integer = 1);
    procedure OpenLinkedFile(const Path: string);
    procedure SaveTo(const Path: string);
    function SaveAs: Boolean;
    procedure SavePdf;
    procedure PdfWhenReady;
    procedure PdfPrint;
    procedure PdfDone(Ok: Boolean; const Why: string);
    procedure PdfCompleted(Sender: TCustomEdgeBrowser; ErrorCode: HRESULT; IsSuccessful: Boolean);
    procedure PdfWatchTick(Sender: TObject);
    procedure ToggleMode;
    procedure ToggleSplit;
    function ConfirmDiscard: Boolean;
    procedure RememberCaret;
    function LineCount: Integer;
    function TopTextLine: Integer;
    procedure SetTopTextLine(Line: Integer);
    procedure PrefixSelection(const Prefix: string);
    procedure ReplaceSelection(const Text: string; CaretBack: Integer);
    procedure WMDropFiles(var Msg: TWMDropFiles); message WM_DROPFILES;
  public
    function IsShortCut(var Message: TWMKey): Boolean; override;
  end;

var
  MainForm: TMainForm;

implementation

{$R *.dfm}

uses
  System.IOUtils,
  System.UITypes,
  System.NetEncoding,
  Winapi.ShellAPI,
  Winapi.DwmApi,
  Winapi.UxTheme,
  SynEditTextBuffer,
  SynEditSearch,
  SynEditKeyCmds,
  Winapi.ActiveX,
  Winapi.EdgeUtils,
  System.Win.Registry,
  System.Math,
  System.Types,
  Nys.EditCommands;

function WindowsAppsUseDark: Boolean;
var
  Reg: TRegistry;
begin
  Result := False;
  Reg := TRegistry.Create(KEY_READ);
  try
    Reg.RootKey := HKEY_CURRENT_USER;
    if Reg.OpenKeyReadOnly('Software\Microsoft\Windows\CurrentVersion\Themes\Personalize') then
      if Reg.ValueExists('AppsUseLightTheme') then
        Result := Reg.ReadInteger('AppsUseLightTheme') = 0;
  finally
    Reg.Free;
  end;
end;

const
  { FRendered when the page does not show the text, whatever the text is }
  NotRendered = #0;

{ C:\dir\name.md -> file:///C:/dir/name.md, and a network path
  \\server\share\name.md -> file://server/share/name.md. }
function PathToFileUrl(const APath: string): string;
var
  I: Integer;
  C: Char;
begin
  if APath.StartsWith('\\') then
    Result := 'file:'
  else
    Result := 'file:///';
  for I := 1 to Length(APath) do
  begin
    C := APath[I];
    if C = '\' then
      Result := Result + '/'
    else if C = ' ' then
      Result := Result + '%20'
    else if C = '#' then
      Result := Result + '%23'
    else if C = '%' then
      Result := Result + '%25'
    else
      Result := Result + C;
  end;
end;

{ file:///C:/dir/name.md#part  ->  C:\dir\name.md, and
  file://server/share/name.md  ->  \\server\share\name.md.  Empty when it is
  not a file URL. }
function FileUrlToPath(const Url: string): string;
var
  P, Slashes: Integer;
begin
  Result := '';
  if not Url.StartsWith('file:', True) then
    Exit;
  Result := Copy(Url, Length('file:') + 1, MaxInt);
  Slashes := 0;
  while (Slashes < Length(Result)) and (Result[Slashes + 1] = '/') do
    Inc(Slashes);
  Delete(Result, 1, Slashes);
  { two slashes, or more than three, are followed by a server name }
  if (Slashes = 2) or (Slashes > 3) then
    Result := '//' + Result
  else if Slashes <> 3 then
  begin
    Result := '';
    Exit;
  end;
  P := Pos('#', Result);
  if P > 0 then
    Result := Copy(Result, 1, P - 1);
  P := Pos('?', Result);
  if P > 0 then
    Result := Copy(Result, 1, P - 1);
  try
    Result := TNetEncoding.URL.Decode(Result, []);
  except
    Result := '';
  end;
  Result := StringReplace(Result, '/', '\', [rfReplaceAll]);
end;

function IsMarkdownFile(const Path: string): Boolean;
var
  Ext: string;
begin
  Ext := LowerCase(ExtractFileExt(Path));
  Result := (Ext = '.md') or (Ext = '.markdown') or (Ext = '.mdown') or (Ext = '.txt');
end;

{ Time and size of a file. False when it is not there. }
function FileStamp(const Path: string; out Time: TDateTime; out Size: Int64): Boolean;
var
  SR: TSearchRec;
begin
  Result := FindFirst(Path, faAnyFile, SR) = 0;
  if Result then
  begin
    Time := SR.TimeStamp;
    Size := SR.Size;
    System.SysUtils.FindClose(SR);
  end;
end;

function SameBytes(const A, B: TBytes): Boolean;
begin
  Result := (Length(A) = Length(B)) and
    ((Length(A) = 0) or CompareMem(@A[0], @B[0], Length(A)));
end;

{ Rendered pages a crashed copy of the program left in %TEMP%. Only files
  more than a day old go, so a copy that is running now keeps its page. }
procedure DeleteOldPreviews;
var
  Dir, Name: string;
begin
  Dir := TPath.Combine(TPath.GetTempPath, 'NowYouSee');
  if not TDirectory.Exists(Dir) then
    Exit;
  try
    for Name in TDirectory.GetFiles(Dir, 'preview-*.html') do
      if Now - TFile.GetLastWriteTime(Name) > 1 then
        System.SysUtils.DeleteFile(Name);
  except
    { not worth a message }
  end;
end;

function JsonInt(const Json: string; Fallback: Integer): Integer;
var
  T: string;
begin
  T := Trim(Json);
  if (Length(T) >= 2) and (T[1] = '"') and (T[Length(T)] = '"') then
    T := Copy(T, 2, Length(T) - 2);
  Result := StrToIntDef(T, Fallback);
end;

procedure TMainForm.CreateViewAndEditor;
var
  Loader: string;
  Key: Integer;
begin
  FEditor := TSynEdit.Create(Self);
  FEditor.Parent := Host;
  FEditor.Align := alClient;
  FEditor.Visible := False;
  FEditor.StyleElements := [];
  FHighlighter := TNysMarkdownSyn.Create(Self);
  FEditor.Highlighter := FHighlighter;
  FEditor.Font.Name := 'Cascadia Mono';
  if FEditor.Font.Name <> 'Cascadia Mono' then
    FEditor.Font.Name := 'Consolas';
  FEditor.Font.Size := 11;
  FEditor.WantTabs := True;
  FEditor.TabWidth := 4;
  FEditor.Options := FEditor.Options + [eoTabsToSpaces, eoTabIndent];
  FEditor.RightEdge := 0;
  FEditor.ScrollBars := ssBoth;
  FEditor.Gutter.ShowLineNumbers := True;
  FEditor.Gutter.AutoSize := True;
  FEditor.WordWrap := True;
  FEditor.OnChange := EditorChanged;
  FEditor.OnStatusChange := EditorStatus;
  FEditor.BorderStyle := bsNone;
  FEditor.SearchEngine := TSynEditSearch.Create(Self);
  { Ctrl+Y is redo, as everywhere else in Windows. The editor's own meaning
    for it is "delete the line". Ctrl+Shift+Z stays redo as well. }
  Key := FEditor.Keystrokes.FindCommand(ecDeleteLine);
  if Key >= 0 then
    FEditor.Keystrokes[Key].Command := ecRedo;

  { between the editor and the page, in Split }
  FSplitter := TSplitter.Create(Self);
  FSplitter.Parent := Host;
  FSplitter.Align := alLeft;
  FSplitter.Width := 6;
  FSplitter.MinSize := 200;
  FSplitter.AutoSnap := False;
  FSplitter.ResizeStyle := rsUpdate;
  FSplitter.Visible := False;
  FSplitter.OnMoved := SplitterMoved;
  FSplitRatio := 0.5;
  Host.OnResize := HostResize;

  { the outline: the headings of the document, down the left side. The
    margin leaves one pixel of the host showing, as the line beside it. }
  FOutline := TListBox.Create(Self);
  FOutline.Parent := Host;
  FOutline.Align := alLeft;
  FOutline.AlignWithMargins := True;
  FOutline.Margins.SetBounds(0, 0, 1, 0);
  FOutline.Width := 239;
  FOutline.BorderStyle := bsNone;
  FOutline.Style := lbOwnerDrawFixed;
  FOutline.ItemHeight := MulDiv(24, CurrentPPI, 96);
  FOutline.StyleElements := [];
  FOutline.TabStop := False;
  FOutline.Visible := False;
  FOutline.OnDrawItem := OutlineDraw;
  FOutline.OnClick := OutlineItemClick;

  FLive := TTimer.Create(Self);
  FLive.Enabled := False;
  FLive.Interval := 350;
  FLive.OnTimer := LiveTick;
  FSync := TTimer.Create(Self);
  FSync.Enabled := False;
  FSync.Interval := 30;
  FSync.OnTimer := SyncTick;
  FRecentMenu := TPopupMenu.Create(Self);

  FView := TEdgeBrowser.Create(Self);
  FView.Parent := Host;
  FView.Align := alClient;
  FView.UserDataFolder := TPath.Combine(GetEnvironmentVariable('LOCALAPPDATA'), 'NowYouSee\WebView2');
  ForceDirectories(FView.UserDataFolder);
  FView.OnCreateWebViewCompleted := WebViewCreated;
  FView.OnNavigationCompleted := WebNavCompleted;
  FView.OnNavigationStarting := WebNavStarting;
  FView.OnZoomFactorChanged := WebZoomChanged;
  FView.OnWebMessageReceived := WebMessage;
  FView.OnPrintToPDFCompleted := PdfCompleted;

  Loader := ExtractFilePath(ParamStr(0)) + 'WebView2Loader.dll';
  if FileExists(Loader) then
    SetWebView2Path(Loader);
  FView.CreateWebView;
end;

procedure TMainForm.ApplyEditorColors;
begin
  FEditor.Color := FPalette.Editor;
  FEditor.Font.Color := FPalette.EditorText;
  FEditor.Font.Size := Round(11 * FSettings.ZoomPercent / 100);
  if FEditor.Font.Size < 8 then
    FEditor.Font.Size := 8;
  FEditor.Gutter.Color := FPalette.Gutter;
  FEditor.Gutter.Font.Color := FPalette.Muted;
  FEditor.Gutter.BorderColor := FPalette.Border;
  FEditor.ActiveLineColor := FPalette.ActiveLine;
  FEditor.SelectedColor.Background := FPalette.Selection;
  FEditor.SelectedColor.Foreground := FPalette.EditorText;
  { Markdown syntax in the marker color, prose in the text color. }
  FHighlighter.TextAttr.Foreground := FPalette.EditorText;
  FHighlighter.TextAttr.Background := clNone;
  FHighlighter.HeadingAttr.Foreground := FPalette.EditorText;
  FHighlighter.HeadingAttr.Background := clNone;
  FHighlighter.MarkerAttr.Foreground := FPalette.Marker;
  FHighlighter.MarkerAttr.Background := clNone;
  FHighlighter.UrlAttr.Foreground := FPalette.Marker;
  FHighlighter.UrlAttr.Background := clNone;
  FHighlighter.CodeAttr.Foreground := FPalette.EditorText;
  FHighlighter.CodeAttr.Background := FPalette.CodeBack;
  { dark or light scroll bars }
  FEditor.HandleNeeded;
  if FEditor.HandleAllocated then
  begin
    if FPalette.Dark then
      SetWindowTheme(FEditor.Handle, 'DarkMode_Explorer', nil)
    else
      SetWindowTheme(FEditor.Handle, 'Explorer', nil);
  end;
  FEditor.Invalidate;
end;

{ Between HoldPaint and ReleasePaint the window draws nothing, however many
  controls are shown, hidden or moved. ReleasePaint then draws the whole
  window at once, in its final layout. The calls nest. }
procedure TMainForm.HoldPaint;
begin
  { not before the window is on screen: turning drawing back on would show it }
  if (FPaintHeld = 0) and not (HandleAllocated and IsWindowVisible(Handle)) then
    Exit;
  Inc(FPaintHeld);
  if FPaintHeld = 1 then
    SendMessage(Handle, WM_SETREDRAW, WPARAM(False), 0);
end;

procedure TMainForm.ReleasePaint;
begin
  if FPaintHeld = 0 then
    Exit;
  Dec(FPaintHeld);
  if FPaintHeld = 0 then
  begin
    SendMessage(Handle, WM_SETREDRAW, WPARAM(True), 0);
    RedrawWindow(Handle, nil, 0, RDW_INVALIDATE or RDW_ERASE or RDW_FRAME or
      RDW_ALLCHILDREN);
    { the bars first: they are quick, and the editor can take a moment }
    Bar.Update;
    EditBar.Update;
    FindBar.Update;
    Update;
  end;
end;

procedure TMainForm.ShowMode;
begin
  HoldPaint;
  try
    BtnView.Down := not FEditing;
    BtnEdit.Down := FEditing and not FSplit;
    BtnSplit.Down := FSplit;
    { Top-aligned panels stack in the order of their Top. Bar stays where it
      is: moving it, even for a moment, shows as a jump. The rest is placed
      with alignment off, so the form is laid out once. }
    DisableAlign;
    try
      EditBar.Visible := FEditing;
      FindBar.Visible := FEditing and FFindOpen;
      EditBar.Top := Bar.Top + Bar.Height;
      FindBar.Top := EditBar.Top + EditBar.Height;
    finally
      EnableAlign;
    end;
  finally
    ReleasePaint;
  end;
end;

{ What is inside the host, side by side: the outline if it is on, then the
  editor, and in Split the splitter and the page. The editor keeps its
  share of the width when the window changes size. }
procedure TMainForm.LayoutHost;
var
  Avail: Integer;
begin
  if FInLayout then
    Exit;
  FInLayout := True;
  Host.DisableAlign;
  try
    FOutline.Visible := FSettings.ShowOutline;
    FOutline.Left := 0;
    if FSplit then
    begin
      Avail := Host.ClientWidth - Host.Padding.Left - Host.Padding.Right - FSplitter.Width;
      if FOutline.Visible then
        Dec(Avail, FOutline.Width + FOutline.Margins.Right);
      FEditor.Align := alLeft;
      FEditor.Width := Max(120, Round(Avail * FSplitRatio));
      { left to right in the order of their Left }
      FEditor.Left := FOutline.Width + 8;
      FSplitter.Visible := True;
      FSplitter.Left := FEditor.Left + FEditor.Width + 8;
    end
    else
    begin
      FSplitter.Visible := False;
      FEditor.Align := alClient;
    end;
  finally
    Host.EnableAlign;
    FInLayout := False;
  end;
end;

procedure TMainForm.HostResize(Sender: TObject);
begin
  if FSplit then
    LayoutHost;
end;

procedure TMainForm.SplitterMoved(Sender: TObject);
var
  Avail: Integer;
begin
  Avail := Host.ClientWidth - Host.Padding.Left - Host.Padding.Right - FSplitter.Width;
  if FOutline.Visible then
    Dec(Avail, FOutline.Width + FOutline.Margins.Right);
  if Avail > 0 then
    FSplitRatio := EnsureRange(FEditor.Width / Avail, 0.15, 0.85);
end;

{ The line the page should be level with, when it follows the editor: the
  first line the editor shows. AtEnd when the editor is at its last line,
  so the page goes to its end as well. Outside Split it is the caret's
  line, or 0 to leave the page where it is. }
procedure TMainForm.SyncTarget(out Line: Integer; out AtEnd: Boolean);
begin
  AtEnd := False;
  if FSplit then
  begin
    Line := TopTextLine;
    AtEnd := (FEditor.TopLine > 1) and
      (FEditor.TopLine + FEditor.LinesInWindow > FEditor.DisplayRowCount);
  end
  else if FKeepViewPlace then
    Line := 0
  else
    Line := FCaretLine;
end;

procedure TMainForm.SyncPreview(Line: Integer; AtEnd: Boolean);
begin
  if (not FWebReady) or (Line < 1) then
    Exit;
  if AtEnd then
    FView.ExecuteScript('nysSync(' + IntToStr(Line) + ',true)')
  else
    FView.ExecuteScript('nysSync(' + IntToStr(Line) + ',false)');
end;

{ Gives the page a new body, in place. It keeps its position, or goes to
  Line. }
procedure TMainForm.PostBody(const Html: string; Line: Integer; AtEnd: Boolean);
var
  Json: string;
begin
  Json := '{"html":' + JsonString(Html) + ',"line":' + IntToStr(Line) + ',"end":';
  if AtEnd then
    Json := Json + 'true}'
  else
    Json := Json + 'false}';
  FView.DefaultInterface.PostWebMessageAsJson(PChar(Json));
end;

{ A moment after the last change to the text: the page in Split, and the
  outline. A long document takes longer to render, so it waits longer. }
procedure TMainForm.LiveTick(Sender: TObject);
var
  Started: Cardinal;
begin
  FLive.Enabled := False;
  Started := GetTickCount;
  if FSettings.ShowOutline then
    UpdateOutline;
  if FSplit then
    RefreshView;
  FLive.Interval := EnsureRange(Integer(GetTickCount - Started) * 4, 350, 2500);
end;

{ The editor was scrolled in Split: bring the page level with it. }
procedure TMainForm.SyncTick(Sender: TObject);
var
  Line: Integer;
  AtEnd: Boolean;
begin
  FSync.Enabled := False;
  if not (FSplit and FPageReady) or FLive.Enabled then
    Exit;
  SyncTarget(Line, AtEnd);
  SyncPreview(Line, AtEnd);
end;

{ The page reports the first line it shows, a moment after it is scrolled. }
procedure TMainForm.WebMessage(Sender: TCustomEdgeBrowser; Args: TWebMessageReceivedEventArgs);
var
  P: PChar;
  S: string;
begin
  P := nil;
  if Failed(Args.ArgsInterface.TryGetWebMessageAsString(P)) or (P = nil) then
    Exit;
  S := P;
  CoTaskMemFree(P);
  if S.StartsWith('top:') then
  begin
    FViewTop := StrToIntDef(Copy(S, 5, MaxInt), FViewTop);
    if not FEditing then
      MarkOutlinePlace;
  end
  else if S = 'pdf-ready' then
    PdfPrint;
end;

{ ---- the outline ---- }

procedure TMainForm.UpdateOutline;
var
  I: Integer;
begin
  if not FSettings.ShowOutline then
    Exit;
  FHeadings := MarkdownOutline(FEditor.Text);
  FOutline.Items.BeginUpdate;
  try
    FOutline.Items.Clear;
    for I := 0 to High(FHeadings) do
      FOutline.Items.Add(FHeadings[I].Title);
  finally
    FOutline.Items.EndUpdate;
  end;
  MarkOutlinePlace;
end;

{ Selects the heading the caret, or the top of the page, is under. }
procedure TMainForm.MarkOutlinePlace;
var
  I, Line, Found: Integer;
begin
  if not FSettings.ShowOutline then
    Exit;
  if FEditing then
    Line := FEditor.CaretY
  else
    Line := FViewTop + 1;
  Found := -1;
  for I := 0 to High(FHeadings) do
    if FHeadings[I].Line <= Line then
      Found := I
    else
      Break;
  if (Found < FOutline.Items.Count) and (FOutline.ItemIndex <> Found) then
    FOutline.ItemIndex := Found;
end;

procedure TMainForm.OutlineItemClick(Sender: TObject);
var
  Line: Integer;
begin
  if (FOutline.ItemIndex < 0) or (FOutline.ItemIndex > High(FHeadings)) then
    Exit;
  Line := FHeadings[FOutline.ItemIndex].Line;
  if FEditing then
  begin
    if Line > LineCount then
      Line := LineCount;
    FEditor.CaretXY := BufferCoord(1, Line);
    SetTopTextLine(Line);
    FEditor.SetFocus;
  end
  else
  begin
    FViewTop := Line;
    SyncPreview(Line, False);
  end;
end;

procedure TMainForm.OutlineDraw(Control: TWinControl; Index: Integer; Rect: TRect; State: TOwnerDrawState);
var
  C: TCanvas;
  Level: Integer;
  Text: string;
  R: TRect;
begin
  C := FOutline.Canvas;
  Level := 1;
  if Index <= High(FHeadings) then
    Level := FHeadings[Index].Level;
  if odSelected in State then
    C.Brush.Color := FPalette.BtnOnFace
  else
    C.Brush.Color := FPalette.Panel;
  C.FillRect(Rect);
  C.Font := FOutline.Font;
  if Level = 1 then
    C.Font.Style := [fsBold]
  else
    C.Font.Style := [];
  if Level >= 3 then
    C.Font.Color := FPalette.Muted
  else
    C.Font.Color := FPalette.Text;
  Text := FOutline.Items[Index];
  R := Rect;
  Inc(R.Left, MulDiv(8 + (Level - 1) * 12, CurrentPPI, 96));
  Dec(R.Right, MulDiv(8, CurrentPPI, 96));
  C.Brush.Style := bsClear;
  DrawText(C.Handle, PChar(Text), Length(Text), R,
    DT_LEFT or DT_VCENTER or DT_SINGLELINE or DT_NOPREFIX or DT_END_ELLIPSIS);
  C.Brush.Style := bsSolid;
  { no dotted focus rectangle }
  if odFocused in State then
    C.DrawFocusRect(Rect);
end;

procedure TMainForm.ToggleOutline;
begin
  FSettings.ShowOutline := not FSettings.ShowOutline;
  PersistSettings;
  HoldPaint;
  try
    LayoutHost;
    BtnOutline.Down := FSettings.ShowOutline;
    UpdateOutline;
  finally
    ReleasePaint;
  end;
end;

procedure TMainForm.OutlineClick(Sender: TObject);
begin
  ToggleOutline;
end;

{ ---- Back, Forward and the recent files ---- }

{ Is the open document the one the history points at? An unnamed document
  is never in the history. }
function TMainForm.InHistory: Boolean;
begin
  Result := (FDoc.FilePath <> '') and (FHistPos >= 0) and (FHistPos < FHistory.Count) and
    SameText(FHistory[FHistPos], FDoc.FilePath);
end;

{ Notes where the document is being left, so Back returns to that place. }
procedure TMainForm.LeavePlace;
var
  Line: Integer;
begin
  if not InHistory then
    Exit;
  if FEditing then
    Line := TopTextLine
  else
    Line := FViewTop;
  if Line < 1 then
    Line := 1;
  FHistory.Objects[FHistPos] := TObject(NativeInt(Line));
end;

{ Opens a file the user asked for, and puts it in the history and among the
  recent files. Reading the open file again does not come through here. }
procedure TMainForm.OpenFile(const Path: string);
var
  Full: string;
begin
  Full := ExpandFileName(Path);
  LeavePlace;
  LoadFile(Full);
  while FHistory.Count - 1 > FHistPos do
    FHistory.Delete(FHistory.Count - 1);
  if (FHistory.Count = 0) or not SameText(FHistory[FHistory.Count - 1], Full) then
    FHistory.Add(Full);
  FHistPos := FHistory.Count - 1;
  NoteRecent(FSettings, Full);
  PersistSettings;
  UpdateNavButtons;
end;

procedure TMainForm.GoHistory(Delta: Integer);
var
  Target, Line: Integer;
  Path: string;
begin
  if InHistory then
    Target := FHistPos + Delta
  else if Delta < 0 then
    { from an unnamed document, Back is the last file that was open }
    Target := FHistPos
  else
    Exit;
  if (Target < 0) or (Target >= FHistory.Count) then
    Exit;
  if not ConfirmDiscard then
    Exit;
  LeavePlace;
  Path := FHistory[Target];
  if not FileExists(Path) then
  begin
    MessageDlg(ExtractFileName(Path) + ' is no longer there.', mtInformation, [mbOK], 0);
    FHistory.Delete(Target);
    if FHistPos >= Target then
      Dec(FHistPos);
    UpdateNavButtons;
    Exit;
  end;
  Line := Integer(NativeInt(FHistory.Objects[Target]));
  if Line < 1 then
    Line := 1;
  LoadFile(Path, False, Line);
  FHistPos := Target;
  UpdateNavButtons;
end;

procedure TMainForm.UpdateNavButtons;
var
  CanBack, CanForward: Boolean;
begin
  if FHistory = nil then
    Exit;
  if InHistory then
  begin
    CanBack := FHistPos > 0;
    CanForward := FHistPos < FHistory.Count - 1;
  end
  else
  begin
    CanBack := (FHistPos >= 0) and (FHistPos < FHistory.Count);
    CanForward := False;
  end;
  if BtnBack.Enabled <> CanBack then
    BtnBack.Enabled := CanBack;
  if BtnForward.Enabled <> CanForward then
    BtnForward.Enabled := CanForward;
end;

procedure TMainForm.BackClick(Sender: TObject);
begin
  GoHistory(-1);
end;

procedure TMainForm.ForwardClick(Sender: TObject);
begin
  GoHistory(1);
end;

{ The recent files, as a menu under the button. }
procedure TMainForm.RecentClick(Sender: TObject);
var
  I: Integer;
  Item: TMenuItem;
  P: TPoint;
  Name: string;
begin
  FRecentMenu.Items.Clear;
  for I := 0 to High(FSettings.Recent) do
  begin
    Item := TMenuItem.Create(FRecentMenu);
    Name := StringReplace(ExtractFileName(FSettings.Recent[I]), '&', '&&', [rfReplaceAll]);
    if I < 9 then
      Name := '&' + IntToStr(I + 1) + '   ' + Name;
    { after the tab: the folder, in the column a menu keeps for keys }
    Item.Caption := Name + #9 +
      StringReplace(ExcludeTrailingPathDelimiter(ExtractFilePath(FSettings.Recent[I])), '&', '&&', [rfReplaceAll]);
    Item.Tag := I;
    Item.OnClick := RecentItemClick;
    FRecentMenu.Items.Add(Item);
  end;
  Item := TMenuItem.Create(FRecentMenu);
  if Length(FSettings.Recent) = 0 then
  begin
    Item.Caption := 'No recent files';
    Item.Enabled := False;
    FRecentMenu.Items.Add(Item);
  end
  else
  begin
    Item.Caption := '-';
    FRecentMenu.Items.Add(Item);
    Item := TMenuItem.Create(FRecentMenu);
    Item.Caption := 'Clear this list';
    Item.OnClick := RecentClearClick;
    FRecentMenu.Items.Add(Item);
  end;
  P := BtnRecent.ClientToScreen(Point(0, BtnRecent.Height + 2));
  FRecentMenu.Popup(P.X, P.Y);
end;

procedure TMainForm.RecentItemClick(Sender: TObject);
var
  Index, I: Integer;
  Path: string;
begin
  Index := (Sender as TMenuItem).Tag;
  if (Index < 0) or (Index > High(FSettings.Recent)) then
    Exit;
  Path := FSettings.Recent[Index];
  if not FileExists(Path) then
  begin
    MessageDlg(ExtractFileName(Path) + ' is no longer there. It is taken off the list.',
      mtInformation, [mbOK], 0);
    for I := Index to High(FSettings.Recent) - 1 do
      FSettings.Recent[I] := FSettings.Recent[I + 1];
    SetLength(FSettings.Recent, Length(FSettings.Recent) - 1);
    PersistSettings;
    Exit;
  end;
  if SameText(Path, FDoc.FilePath) then
    Exit;
  if ConfirmDiscard then
    OpenFile(Path);
end;

procedure TMainForm.RecentClearClick(Sender: TObject);
begin
  FSettings.Recent := nil;
  PersistSettings;
end;

{ Has the text changed since it was read or saved? SynEdit's own flag is
  cheap and says "not touched" reliably. When it says "touched", the exact
  answer compares the text, so typing a letter and deleting it again is not
  a change. Exact = False skips that for the status bar of a large file,
  where it would run on every key. }
function TMainForm.IsDirty(Exact: Boolean): Boolean;
begin
  Result := FEditor.Modified;
  if Result and Exact then
    Result := FDoc.IsDirty(FEditor.Text);
end;

procedure TMainForm.MarkClean;
begin
  FDoc.MarkSaved(FEditor.Text);
  FEditor.Modified := False;
end;

procedure TMainForm.ApplyChrome;
const
  DWMWA_USE_IMMERSIVE_DARK_MODE = 20;
var
  UseDark: BOOL;

  procedure InkButtons(Panel: TPanel);
  var
    J: Integer;
  begin
    for J := 0 to Panel.ControlCount - 1 do
      if Panel.Controls[J] is TSpeedButton then
        TSpeedButton(Panel.Controls[J]).Font.Color := FPalette.Text;
    Panel.Invalidate;
  end;

begin
  if FSettings.Theme = tkDark then
    FPalette := DarkPalette
  else
    FPalette := LightPalette;
  ChromePalette := FPalette;

  UseDark := FPalette.Dark;
  DwmSetWindowAttribute(Handle, DWMWA_USE_IMMERSIVE_DARK_MODE, @UseDark, SizeOf(UseDark));

  Color := FPalette.Window;
  Font.Color := FPalette.Text;
  Bar.Color := FPalette.Window;
  EditBar.Color := FPalette.Window;
  { Host is one pixel larger than what it holds, so its own color shows as
    the border. The status bar has none. }
  Host.Color := FPalette.Border;
  FailLabel.Color := FPalette.Editor;
  FailLabel.Font.Color := FPalette.Muted;
  StatusFrame.Color := FPalette.Panel;
  StatusPanel.Color := FPalette.Panel;
  LblPath.Font.Color := FPalette.Text;
  LblPos.Font.Color := FPalette.Text;
  LblEnc.Font.Color := FPalette.Muted;
  BtnZoom.Caption := IntToStr(FSettings.ZoomPercent) + '%';
  if BtnTheme.IconName = '' then
  begin
    if FSettings.Theme = tkDark then
      BtnTheme.Caption := 'Light'
    else
      BtnTheme.Caption := 'Dark';
  end;
  FindBar.Color := FPalette.Window;
  { the find boxes have the same one-pixel border as the editor }
  FindFrame.Color := FPalette.Border;
  FindFill.Color := FPalette.Editor;
  EdFind.Color := FPalette.Editor;
  EdFind.Font.Color := FPalette.EditorText;
  ReplaceFrame.Color := FPalette.Border;
  ReplaceFill.Color := FPalette.Editor;
  EdReplace.Color := FPalette.Editor;
  EdReplace.Font.Color := FPalette.EditorText;
  LblFind.Font.Color := FPalette.Muted;
  FSplitter.Color := FPalette.Border;
  FOutline.Color := FPalette.Panel;
  FOutline.Font.Color := FPalette.Text;
  FOutline.HandleNeeded;
  if FOutline.HandleAllocated then
  begin
    if FPalette.Dark then
      SetWindowTheme(FOutline.Handle, 'DarkMode_Explorer', nil)
    else
      SetWindowTheme(FOutline.Handle, 'Explorer', nil);
  end;
  FOutline.Invalidate;
  BtnOutline.Down := FSettings.ShowOutline;
  InkButtons(Bar);
  InkButtons(EditBar);
  InkButtons(FindBar);
  ShowMode;
  ApplyEditorColors;
  UpdateStatus;
end;

{ Gives the buttons their icons. A button keeps the caption it has in the
  form file only when KeepCaption says so, or when its icon is not in the
  program, so a build without the icons still has readable buttons. }
procedure TMainForm.AssignIcons;

  procedure Icon(Button: TSpeedButton; const Name: string; Size: Integer;
    KeepCaption: Boolean = False);
  begin
    if not HasIcon(Name) then
      Exit;
    Button.IconName := Name;
    Button.IconSize := Size;
    if not KeepCaption then
      Button.Caption := '';
  end;

begin
  { the main bar }
  Icon(BtnView, 'view', 16, True);
  Icon(BtnEdit, 'edit', 16, True);
  Icon(BtnSplit, 'split', 16, True);
  Icon(BtnBack, 'back', 16);
  Icon(BtnForward, 'forward', 16);
  Icon(BtnRecent, 'recent', 16);
  Icon(BtnOutline, 'outline', 16);
  Icon(BtnNew, 'new', 16);
  Icon(BtnOpen, 'open', 16);
  Icon(BtnSave, 'save', 16);
  Icon(BtnPdf, 'pdf', 16);
  Icon(BtnTheme, 'theme', 16);
  Icon(BtnClose, 'close', 16);
  { the format bar. Headings, bold, italic and strikethrough stay as
    letters: they are their own best picture. }
  Icon(BtnCode, 'code', 16);
  Icon(BtnLink, 'link', 16);
  Icon(BtnImage, 'image', 16);
  Icon(BtnQuote, 'quote', 16);
  Icon(BtnList, 'list', 16);
  Icon(BtnNumber, 'number', 16);
  Icon(BtnTask, 'task', 16);
  Icon(BtnFence, 'fence', 16);
  Icon(BtnTable, 'table', 16);
  Icon(BtnRule, 'rule', 16);
  Icon(BtnUndo, 'undo', 16);
  Icon(BtnRedo, 'redo', 16);
  { the find bar }
  Icon(BtnFindPrev, 'prev', 16);
  Icon(BtnFindNext, 'next', 16);
  Icon(BtnFindClose, 'close', 16);
end;

procedure TMainForm.ShowCaretPos;
begin
  if FEditing then
    LblPos.Caption := 'Ln ' + IntToStr(FEditor.CaretY) + ', Col ' + IntToStr(FEditor.CaretX)
  else
    LblPos.Caption := 'View';
end;

procedure TMainForm.UpdateStatus;
var
  Name, Title: string;
  Dirty: Boolean;
begin
  Dirty := IsDirty(LineCount <= 5000);
  if FDoc.FilePath = '' then
  begin
    Name := 'Untitled';
    LblPath.Caption := 'Untitled.  Open a Markdown file, or drop one onto the window.';
  end
  else
  begin
    Name := ExtractFileName(FDoc.FilePath);
    LblPath.Caption := FDoc.FilePath;
  end;
  LblPath.Hint := FDoc.FilePath;
  LblEnc.Caption := EncodingName(FDoc.Encoding);
  { the title says which mode this is: "notes.md - NowYouSee.md - Markdown Editor" }
  if FEditing then
    Title := Name + '  '#$2014'  ' + AppName + ' - Markdown Editor'
  else
    Title := Name + '  '#$2014'  ' + AppName + ' - Markdown Viewer';
  if Dirty then
  begin
    LblState.Caption := 'Edited';
    LblState.Font.Color := FPalette.Dirty;
    BtnSave.Font.Color := FPalette.Dirty;
    Caption := #$25CF'  ' + Title;
  end
  else
  begin
    LblState.Caption := '';
    BtnSave.Font.Color := FPalette.Text;
    Caption := Title;
  end;
  if BtnUndo.Enabled <> FEditor.CanUndo then
    BtnUndo.Enabled := FEditor.CanUndo;
  if BtnRedo.Enabled <> FEditor.CanRedo then
    BtnRedo.Enabled := FEditor.CanRedo;
  ShowCaretPos;
  UpdateNavButtons;
end;

procedure TMainForm.EditorChanged(Sender: TObject);
begin
  if FLoading then
    Exit;
  UpdateStatus;
  ScheduleLive;
end;

{ The page in Split and the outline follow the text once the changes pause.
  When they do not pause, as with a key held down, they follow about once a
  second all the same. That one is done here and now: a timer does not fire
  while keys are still waiting. }
procedure TMainForm.ScheduleLive;
begin
  if not (FSplit or FSettings.ShowOutline) then
    Exit;
  if not FLive.Enabled then
    FLiveSince := GetTickCount
  else if Cardinal(GetTickCount - FLiveSince) >= Cardinal(Max(1000, Integer(FLive.Interval) * 2)) then
  begin
    LiveTick(nil);
    Exit;
  end;
  FLive.Enabled := False;
  FLive.Enabled := True;
end;

procedure TMainForm.EditorStatus(Sender: TObject; Changes: TSynStatusChanges);
begin
  if FLoading or not FEditing then
    Exit;
  { back to the saved text, or away from it: undo and redo do this }
  if scModified in Changes then
  begin
    UpdateStatus;
    ScheduleLive;
  end;
  if (scCaretX in Changes) or (scCaretY in Changes) then
  begin
    ShowCaretPos;
    if scCaretY in Changes then
      MarkOutlinePlace;
  end;
  if FSplit and (scTopLine in Changes) then
  begin
    FSync.Enabled := False;
    FSync.Enabled := True;
  end;
end;

function TMainForm.LineCount: Integer;
begin
  Result := TSynEditStringList(FEditor.Lines).CountNative;
end;

{ The first line of the text the editor shows. A long line is wrapped over
  several rows of the window, so a row is not a line. }
function TMainForm.TopTextLine: Integer;
begin
  Result := 1;
  if FEditor.TopLine >= 1 then
    Result := Max(1, Integer(FEditor.RowToLine(FEditor.TopLine)));
end;

procedure TMainForm.SetTopTextLine(Line: Integer);
begin
  Line := Max(1, Min(Line, LineCount));
  FEditor.TopLine := FEditor.LineToRow(Line);
end;

procedure TMainForm.RememberCaret;
begin
  FCaretLine := FEditor.CaretY;
  FCaretCol := FEditor.CaretX;
  { a line of the text, not a row of the window: long lines are wrapped }
  FTopLine := TopTextLine;
  if FCaretLine < 1 then
    FCaretLine := 1;
  if FCaretCol < 1 then
    FCaretCol := 1;
end;

{ Draws a bar and its buttons at X, Y of DC, whether or not the bar is on
  screen. PaintTo draws nothing for a hidden panel. }
procedure TMainForm.PaintBarTo(Panel: TPanel; DC: HDC; X, Y: Integer);
var
  I, Saved: Integer;
  Brush: HBRUSH;
  C: TControl;
begin
  Brush := CreateSolidBrush(ColorToRGB(Panel.Color));
  FillRect(DC, Rect(X, Y, X + Panel.Width, Y + Panel.Height), Brush);
  DeleteObject(Brush);
  for I := 0 to Panel.ControlCount - 1 do
  begin
    C := Panel.Controls[I];
    if not (C.Visible and (C is TGraphicControl)) then
      Continue;
    Saved := SaveDC(DC);
    try
      SetViewportOrgEx(DC, X + C.Left, Y + C.Top, nil);
      IntersectClipRect(DC, 0, 0, C.Width, C.Height);
      C.Perform(WM_PAINT, WPARAM(DC), 0);
    finally
      RestoreDC(DC, Saved);
    end;
  end;
end;

{ The rendered page is drawn by another process, on top of this window, and
  it moves and goes at once, whatever this window is doing. What is under it
  has never been painted, and shows for a moment when the page moves down or
  goes. This paints that area as it is about to look: the format bar with
  its buttons, where it is about to be, and the empty editor below it. }
procedure TMainForm.PaintUnderView;
var
  DC: HDC;
  R, Part: TRect;
  Below: Integer;

  procedure Fill(const Area: TRect; Color: TColor);
  var
    Brush: HBRUSH;
  begin
    Brush := CreateSolidBrush(ColorToRGB(Color));
    FillRect(DC, Area, Brush);
    DeleteObject(Brush);
  end;

begin
  if not HandleAllocated then
    Exit;
  { a hidden bar is not kept in line with the window, so place it first }
  EditBar.SetBounds(Bar.Left, Bar.Top + Bar.Height, Bar.Width, EditBar.Height);
  Below := EditBar.Top + EditBar.Height;
  if FFindOpen then
    Inc(Below, FindBar.Height);
  { a DC that does not leave out the child windows }
  DC := GetDCEx(Handle, 0, DCX_CACHE);
  if DC = 0 then
    Exit;
  try
    R := Rect(Host.Left, Bar.Top + Bar.Height, Host.Left + Host.Width,
      Host.Top + Host.Height);
    Part := R;
    Part.Bottom := Below + Host.Margins.Top;
    Fill(Part, FPalette.Window);
    { only where the page is: the outline beside it stays as it is }
    Part := R;
    Part.Top := Below + Host.Margins.Top;
    Part.Left := Host.Left + FView.Left - 1;
    Fill(Part, FPalette.Border);
    InflateRect(Part, -1, -1);
    Fill(Part, FPalette.Editor);
    PaintBarTo(EditBar, DC, EditBar.Left, EditBar.Top);
  finally
    ReleaseDC(Handle, DC);
  end;
end;

{ Split to Edit: the page and the bar beside it are about to go, and the
  editor takes their place. Paints that place in the editor's color first,
  so nothing unpainted shows when the page goes. }
procedure TMainForm.PaintUnderPage;
var
  DC: HDC;
  Brush: HBRUSH;
begin
  if not (HandleAllocated and FView.Visible and FSplitter.Visible) then
    Exit;
  DC := GetDCEx(Handle, 0, DCX_CACHE);
  if DC = 0 then
    Exit;
  try
    Brush := CreateSolidBrush(ColorToRGB(FPalette.Editor));
    FillRect(DC, Rect(Host.Left + FSplitter.Left, Host.Top + 1,
      Host.Left + Host.Width - 1, Host.Top + Host.Height - 1), Brush);
    DeleteObject(Brush);
  finally
    ReleaseDC(Handle, DC);
  end;
end;

{ The order matters. The bars and the editor are laid out and painted while
  the page is still there, and the page goes last, so what it uncovers is
  already finished. }
procedure TMainForm.ShowEditor;
var
  Pos: TBufferCoord;
begin
  { only when the page is about to go: in Split it stays where it is }
  if FView.Visible and not (FEditing and FSplit) then
    PaintUnderView;
  FEditing := True;
  HoldPaint;
  try
    FailLabel.Visible := False;
    LayoutHost;
    FEditor.Visible := True;
    if not FSplit then
      FEditor.BringToFront;
    { the bars first, so the editor has its final size when it is scrolled }
    ShowMode;
    if FCaretLine > LineCount then
      FCaretLine := LineCount;
    if FCaretLine < 1 then
      FCaretLine := 1;
    Pos.Char := FCaretCol;
    Pos.Line := FCaretLine;
    FEditor.CaretXY := Pos;
    if FTopLine > 0 then
      SetTopTextLine(FTopLine);
    UpdateStatus;
    UpdateOutline;
  finally
    ReleasePaint;
  end;
  if FSplit then
    RefreshView
  else
    FView.Visible := False;
  FEditor.SetFocus;
end;

procedure TMainForm.ScrollPreviewTo(Line: Integer);
begin
  if Line < 1 then
    Line := 1;
  SyncPreview(Line, False);
end;

{ Makes the page show the text as it is now.

  The page is loaded once for a file and a theme. After that a change to the
  text is sent to it and it changes in place, which is quick, does not
  flash, and keeps its position. That is what makes Split possible. }
procedure TMainForm.RefreshView;
var
  Html, Dir, Name, Base, Title, Key, Text: string;
  Line: Integer;
  AtEnd: Boolean;
begin
  if not FWebReady then
  begin
    { Still starting, or failed. The text is for a failure only. }
    FView.Visible := False;
    FailLabel.Visible := FWebFailed and not FEditing;
    Exit;
  end;
  { for a PDF made from Edit the page is brought up to date out of sight }
  if not FQuietRefresh then
  begin
    FailLabel.Visible := False;
    FView.Visible := True;
  end;
  SyncTarget(Line, AtEnd);
  FKeepViewPlace := False;
  Key := FDoc.FilePath + '|' + ThemeName(FSettings.Theme);
  Text := FEditor.Text;
  if Key = FPageKey then
  begin
    if FNavigating then
    begin
      { still loading: when it has, it is brought up to date }
      if Line > 0 then
        FPendingScroll := Line;
      Exit;
    end;
    if FPageReady and (FRendered <> NotRendered) then
    begin
      if Text <> FRendered then
      begin
        PostBody(RenderMarkdownFragment(Text), Line, AtEnd);
        FRendered := Text;
      end
      else
        SyncPreview(Line, AtEnd);
      Exit;
    end;
  end;
  Dir := TPath.Combine(TPath.GetTempPath, 'NowYouSee');
  ForceDirectories(Dir);
  Inc(FPreviewSeq);
  { the process id keeps two running copies off each other's page }
  Name := TPath.Combine(Dir, 'preview-' + IntToStr(GetCurrentProcessId) + '-' +
    IntToStr(FPreviewSeq) + '.html');
  if FDoc.FilePath = '' then
  begin
    Base := '';
    Title := 'Untitled';
  end
  else
  begin
    Base := PathToFileUrl(IncludeTrailingPathDelimiter(ExtractFilePath(FDoc.FilePath)));
    Title := ExtractFileName(FDoc.FilePath);
  end;
  Html := BuildPreviewPage(RenderMarkdownFragment(Text), Title, Base, ThemeName(FSettings.Theme));
  TFile.WriteAllBytes(Name, TEncoding.UTF8.GetBytes(Html));
  FRendered := Text;
  FPendingScroll := Line;
  FPageKey := Key;
  FPageReady := False;
  FNavigating := True;
  FViewTop := Max(1, Line);
  if (FDeleteAfterNav <> '') and FileExists(FDeleteAfterNav) then
    System.SysUtils.DeleteFile(FDeleteAfterNav);
  FDeleteAfterNav := FPreviewFile;
  FPreviewFile := Name;
  FPreviewUrl := PathToFileUrl(Name);
  FView.Navigate(FPreviewUrl);
end;

procedure TMainForm.BeginView;
begin
  if FEditing then
    RememberCaret;
  { coming from Split the page is already where the reader wants it }
  FKeepViewPlace := FKeepViewPlace or (FSplit and FPageReady);
  FEditing := False;
  FSplit := False;
  FLive.Enabled := False;
  HoldPaint;
  try
    FEditor.Visible := False;
    LayoutHost;
    ShowMode;
    UpdateStatus;
    RefreshView;
    UpdateOutline;
  finally
    ReleasePaint;
  end;
end;

{ To Edit, or to Split. From View the editor opens at the part of the page
  being read. Between Edit and Split only the page comes or goes. }
procedure TMainForm.BeginEdit(Split: Boolean);
var
  Token: Integer;
begin
  if FEditing then
  begin
    if FSplit = Split then
      Exit;
    FSplit := Split;
    if not FSplit then
      PaintUnderPage;
    HoldPaint;
    try
      LayoutHost;
      ShowMode;
      UpdateStatus;
      if FSplit then
        RefreshView;
    finally
      ReleasePaint;
    end;
    if not FSplit then
    begin
      { the page goes last, and the editor is drawn again where it was }
      FView.Visible := False;
      RedrawWindow(Host.Handle, nil, 0, RDW_INVALIDATE or RDW_ERASE or RDW_FRAME or
        RDW_ALLCHILDREN or RDW_UPDATENOW);
    end;
    FEditor.SetFocus;
    Exit;
  end;
  FSplit := Split;
  if FWebReady and (not FEditing) and FView.Visible then
  begin
    Inc(FToken);
    Token := FToken;
    RememberCaret;
    FView.ExecuteScript('nysTopLine()',
      procedure(Sender: TCustomEdgeBrowser; AResult: HRESULT; const AResultObjectAsJson: string)
      begin
        if Token <> FToken then
          Exit;
        if Succeeded(AResult) then
        begin
          FCaretLine := JsonInt(AResultObjectAsJson, FCaretLine);
          FCaretCol := 1;
          FTopLine := FCaretLine;
        end;
        ShowEditor;
      end);
  end
  else
    ShowEditor;
end;

procedure TMainForm.ViewClick(Sender: TObject);
begin
  if not FEditing then
    Exit;
  BeginView;
end;

procedure TMainForm.EditClick(Sender: TObject);
begin
  BeginEdit(False);
end;

procedure TMainForm.SplitClick(Sender: TObject);
begin
  BeginEdit(True);
end;

procedure TMainForm.ToggleMode;
begin
  if FEditing then
    BeginView
  else
    BeginEdit(False);
end;

{ Ctrl+Shift+E: into Split, and out of it to Edit. }
procedure TMainForm.ToggleSplit;
begin
  BeginEdit(not FSplit);
end;

procedure TMainForm.CloseClick(Sender: TObject);
begin
  Close;
end;

procedure TMainForm.SetZoom(Percent: Integer; Persist: Boolean);
begin
  if Percent < 50 then
    Percent := 50;
  if Percent > 200 then
    Percent := 200;
  FSettings.ZoomPercent := Percent;
  if FWebReady then
    FView.ZoomFactor := Percent / 100;
  if Persist then
    PersistSettings;
  ApplyChrome;
end;

procedure TMainForm.ZoomOutClick(Sender: TObject);
begin
  SetZoom(FSettings.ZoomPercent - 10, True);
end;

procedure TMainForm.ZoomInClick(Sender: TObject);
begin
  SetZoom(FSettings.ZoomPercent + 10, True);
end;

procedure TMainForm.ZoomResetClick(Sender: TObject);
begin
  SetZoom(100, True);
end;

procedure TMainForm.ThemeClick(Sender: TObject);
begin
  if FSettings.Theme = tkDark then
    FSettings.Theme := tkLight
  else
    FSettings.Theme := tkDark;
  PersistSettings;
  FRendered := NotRendered;
  ApplyChrome;
  if (not FEditing) or FSplit then
    RefreshView;
end;

procedure TMainForm.WebViewCreated(Sender: TCustomEdgeBrowser; AResult: HRESULT);
begin
  FWebReady := Succeeded(AResult);
  FWebFailed := not FWebReady;
  if FWebReady then
    FView.ZoomFactor := FSettings.ZoomPercent / 100
  else if not FEditing then
    FailLabel.Visible := True;
  if FWebReady and ((not FEditing) or FSplit) then
    RefreshView;
end;

procedure TMainForm.WebNavCompleted(Sender: TCustomEdgeBrowser; IsSuccess: Boolean;
  WebErrorStatus: COREWEBVIEW2_WEB_ERROR_STATUS);
begin
  FNavigating := False;
  FPageReady := IsSuccess;
  if FPdfAfterNav then
  begin
    FPdfAfterNav := False;
    if IsSuccess then
      PdfWhenReady
    else
      PdfDone(False, 'The page could not be loaded.');
  end;
  if IsSuccess and (FPendingScroll > 0) then
    ScrollPreviewTo(FPendingScroll);
  FPendingScroll := 0;
  { the text was changed while the page was loading }
  if IsSuccess and FView.Visible and (FRendered <> NotRendered) and (FEditor.Text <> FRendered) then
  begin
    FKeepViewPlace := not FSplit;
    RefreshView;
  end;
  if (FDeleteAfterNav <> '') and FileExists(FDeleteAfterNav) then
    System.SysUtils.DeleteFile(FDeleteAfterNav);
  FDeleteAfterNav := '';
end;

procedure TMainForm.WebNavStarting(Sender: TCustomEdgeBrowser; Args: TNavigationStartingEventArgs);
var
  Uri: PChar;
  Url, Path: string;
begin
  Uri := nil;
  if Failed(Args.ArgsInterface.Get_Uri(Uri)) or (Uri = nil) then
    Exit;
  Url := Uri;
  CoTaskMemFree(Uri);
  if SameText(Url, FPreviewUrl) then
    Exit;
  if (Url = '') or Url.StartsWith('about:') then
    Exit;
  Args.ArgsInterface.Set_Cancel(1);
  if Url.StartsWith('http://') or Url.StartsWith('https://') or Url.StartsWith('mailto:') then
    ShellExecute(0, 'open', PChar(Url), nil, nil, SW_SHOWNORMAL)
  else
  begin
    { A link to another Markdown file, or a file dropped on the page.
      Open it here, once this event has returned. }
    Path := FileUrlToPath(Url);
    if (Path <> '') and IsMarkdownFile(Path) and FileExists(Path) then
      TThread.ForceQueue(nil,
        procedure
        begin
          OpenLinkedFile(Path);
        end);
  end;
end;

procedure TMainForm.OpenLinkedFile(const Path: string);
begin
  if SameText(Path, FDoc.FilePath) then
    Exit;
  if ConfirmDiscard then
    OpenFile(Path);
end;

procedure TMainForm.WebZoomChanged(Sender: TCustomEdgeBrowser; AZoomFactor: Double);
var
  Percent: Integer;
begin
  Percent := Round(AZoomFactor * 100);
  if Percent < 50 then
    Percent := 50;
  if Percent > 200 then
    Percent := 200;
  if Percent = FSettings.ZoomPercent then
    Exit;
  FSettings.ZoomPercent := Percent;
  PersistSettings;
  ApplyChrome;
end;

function TMainForm.ConfirmDiscard: Boolean;
var
  Answer: Integer;
begin
  Result := True;
  if not IsDirty then
    Exit;
  Answer := MessageDlg('Save changes before closing this file?', mtConfirmation, [mbYes, mbNo, mbCancel], 0);
  if Answer = mrYes then
  begin
    SaveClick(nil);
    Result := not IsDirty;
  end
  else
    Result := Answer = mrNo;
end;

{ KeepPlace is for reading the same file again: the caret and the scroll
  position stay where they were. }
procedure TMainForm.LoadFile(const Path: string; KeepPlace: Boolean; AtLine: Integer);
var
  Raw, EditorBreak: string;
  Enc: TNysEncoding;
  Bom: Boolean;
  Line: Integer;
begin
  Raw := DecodeText(TFile.ReadAllBytes(Path), Enc, Bom);
  if KeepPlace then
  begin
    { in View, FCaretLine already holds the line at the top of the page }
    if FEditing then
      RememberCaret;
  end
  else
  begin
    FCaretLine := AtLine;
    FCaretCol := 1;
    FTopLine := AtLine;
    FViewTop := AtLine;
  end;
  FDoc.FilePath := Path;
  FDoc.Encoding := Enc;
  FDoc.HadBom := Bom;
  FDoc.LineEnding := DetectLineEnding(Raw);
  EditorBreak := FEditor.Lines.LineBreak;
  if EditorBreak = '' then
    EditorBreak := sLineBreak;
  FLoading := True;
  try
    FEditor.Text := ToEditorNewlines(Raw, EditorBreak);
    { Undo must not reach back into the file that was open before. }
    FEditor.ClearUndo;
  finally
    FLoading := False;
  end;
  MarkClean;
  NoteDiskState;
  FForceReload := False;
  { the same file read again changes in place; another file is a new page }
  if not KeepPlace then
    FRendered := NotRendered;
  Line := FCaretLine;
  if Line > LineCount then
    Line := LineCount;
  if Line < 1 then
    Line := 1;
  FEditor.CaretXY := BufferCoord(FCaretCol, Line);
  if FEditing then
    ShowEditor
  else
    BeginView;
end;

procedure TMainForm.NoteDiskState;
begin
  FSeenCount := 0;
  if (FDoc.FilePath = '') or not FileStamp(FDoc.FilePath, FDiskTime, FDiskSize) then
  begin
    FDiskTime := 0;
    FDiskSize := -1;
  end;
end;

{ An empty, unnamed document, opened in Edit. }
procedure TMainForm.NewFile;
begin
  if not ConfirmDiscard then
    Exit;
  FDoc.FilePath := '';
  FDoc.Encoding := neUtf8;
  FDoc.HadBom := False;
  FDoc.LineEnding := sLineBreak;
  FCaretLine := 1;
  FCaretCol := 1;
  FTopLine := 1;
  FLoading := True;
  try
    FEditor.Text := '';
    FEditor.ClearUndo;
  finally
    FLoading := False;
  end;
  MarkClean;
  NoteDiskState;
  FForceReload := False;
  FRendered := NotRendered;
  ShowEditor;
end;

procedure TMainForm.NewClick(Sender: TObject);
begin
  NewFile;
end;

{ The guide is docs\Sample.md, compiled into the program. It opens in View
  as an unnamed document, so it can be changed and saved as a copy. }
procedure TMainForm.ShowGuide;
var
  Res: TResourceStream;
  Bytes: TBytes;
  EditorBreak: string;
begin
  if FindResource(HInstance, 'GUIDE', RT_RCDATA) = 0 then
    Exit;
  if not ConfirmDiscard then
    Exit;
  Res := TResourceStream.Create(HInstance, 'GUIDE', RT_RCDATA);
  try
    SetLength(Bytes, Res.Size);
    if Res.Size > 0 then
      Res.ReadBuffer(Bytes[0], Res.Size);
  finally
    Res.Free;
  end;
  FDoc.FilePath := '';
  FDoc.Encoding := neUtf8;
  FDoc.HadBom := False;
  FDoc.LineEnding := sLineBreak;
  FCaretLine := 1;
  FCaretCol := 1;
  FTopLine := 1;
  EditorBreak := FEditor.Lines.LineBreak;
  if EditorBreak = '' then
    EditorBreak := sLineBreak;
  FLoading := True;
  try
    FEditor.Text := ToEditorNewlines(TEncoding.UTF8.GetString(Bytes), EditorBreak);
    FEditor.ClearUndo;
  finally
    FLoading := False;
  end;
  MarkClean;
  NoteDiskState;
  FForceReload := False;
  FRendered := NotRendered;
  FEditor.CaretXY := BufferCoord(1, 1);
  BeginView;
end;

procedure TMainForm.HelpClick(Sender: TObject);
begin
  ShowGuide;
end;

{ False when the file could not be read, which happens while the other
  program still has it open. }
function TMainForm.ReloadFromDisk: Boolean;
begin
  Result := False;
  if (not FEditing) and FWebReady and FView.Visible then
  begin
    { stay at the part of the page being read: the page changes in place }
    FCaretLine := FViewTop;
    FCaretCol := 1;
    FTopLine := FViewTop;
    FKeepViewPlace := FPageReady;
  end;
  try
    LoadFile(FDoc.FilePath, True);
    Result := True;
  except
    { the next tick tries again }
  end;
end;

{ Once a second: has another program changed the open file?

  A change is acted on only when the same new time and size have been seen
  twice, so a file that is still being written is left alone. With no
  edits here the file is simply read again. With edits here the user is
  asked, once per change, and only while this program is in front. }
procedure TMainForm.WatchTick(Sender: TObject);
var
  T: TDateTime;
  S: Int64;
begin
  if FChecking or FLoading or (FDoc.FilePath = '') or (Application.ModalLevel > 0) then
    Exit;
  if not FileStamp(FDoc.FilePath, T, S) then
    Exit;
  if FForceReload then
  begin
    { the user said yes to a reload that could not read the file yet }
    FChecking := True;
    try
      ReloadFromDisk;
    finally
      FChecking := False;
    end;
    Exit;
  end;
  if (T = FDiskTime) and (S = FDiskSize) then
  begin
    FSeenCount := 0;
    Exit;
  end;
  if (FSeenCount = 0) or (T <> FSeenTime) or (S <> FSeenSize) then
  begin
    FSeenTime := T;
    FSeenSize := S;
    FSeenCount := 1;
    Exit;
  end;
  FChecking := True;
  try
    if not IsDirty then
      ReloadFromDisk
    else if Application.Active then
    begin
      { asked once: "No" keeps the edits, and Save will then replace the
        other version, which stays in the .bak file }
      FDiskTime := T;
      FDiskSize := S;
      FSeenCount := 0;
      if MessageDlg(ExtractFileName(FDoc.FilePath) + ' was changed by another program.' +
        sLineBreak + sLineBreak + 'Reload it, and lose the edits made here?',
        mtWarning, [mbYes, mbNo], 0) = mrYes then
        FForceReload := not ReloadFromDisk;
    end;
  finally
    FChecking := False;
  end;
end;

procedure TMainForm.OpenClick(Sender: TObject);
begin
  if not ConfirmDiscard then
    Exit;
  if FDoc.FilePath <> '' then
    OpenDialog.InitialDir := ExtractFilePath(FDoc.FilePath);
  if OpenDialog.Execute then
    OpenFile(OpenDialog.FileName);
end;

{ Writes the text the way the file was found: same line endings, same
  encoding, same byte order mark. The version being replaced is kept beside
  it as <name>.bak.

  When the file already holds exactly these bytes nothing is written, so
  saving twice does not replace the backup with a copy of the file itself. }
procedure TMainForm.SaveTo(const Path: string);
var
  EditorBreak, Content, Name: string;
  Enc: TNysEncoding;
  Bom, Same: Boolean;
  Bytes: TBytes;
  T: TDateTime;
  S: Int64;
begin
  { The watch needs a second or two to see a change. Save can be quicker. }
  if SameText(Path, FDoc.FilePath) and (FDiskSize >= 0) and FileStamp(Path, T, S) and
     ((T <> FDiskTime) or (S <> FDiskSize)) then
  begin
    Name := ExtractFileName(Path);
    if MessageDlg(Name + ' was changed by another program after it was read.' +
      sLineBreak + sLineBreak + 'Save over it? The other version is kept as ' + Name + '.bak.',
      mtWarning, [mbOK, mbCancel], 0) <> mrOk then
      Exit;
  end;
  EditorBreak := FEditor.Lines.LineBreak;
  if EditorBreak = '' then
    EditorBreak := sLineBreak;
  Content := FromEditorNewlines(FEditor.Text, EditorBreak, FDoc.LineEnding);
  Enc := FDoc.Encoding;
  Bom := FDoc.HadBom;
  if (Enc = neAnsi) and not AnsiCanHold(Content) then
  begin
    if MessageDlg('This file is stored as ANSI, and the text now has characters ANSI cannot hold.' +
      sLineBreak + sLineBreak + 'Save it as UTF-8 instead?',
      mtConfirmation, [mbOK, mbCancel], 0) <> mrOk then
      Exit;
    Enc := neUtf8;
    Bom := False;
  end;
  Bytes := EncodeText(Content, Enc, Bom);
  Same := False;
  if FileExists(Path) then
  begin
    Same := SameBytes(TFile.ReadAllBytes(Path), Bytes);
    if not Same then
      TFile.Copy(Path, Path + '.bak', True);
  end;
  if not Same then
    TFile.WriteAllBytes(Path, Bytes);
  { Only after the write worked. }
  FDoc.FilePath := Path;
  FDoc.Encoding := Enc;
  FDoc.HadBom := Bom;
  MarkClean;
  NoteDiskState;
  UpdateStatus;
end;

function TMainForm.SaveAs: Boolean;
var
  Path: string;
begin
  Result := False;
  if FDoc.FilePath = '' then
    SaveDialog.FileName := 'Untitled.md'
  else
  begin
    SaveDialog.InitialDir := ExtractFilePath(FDoc.FilePath);
    SaveDialog.FileName := ExtractFileName(FDoc.FilePath);
  end;
  if not SaveDialog.Execute then
    Exit;
  Path := SaveDialog.FileName;
  if ExtractFileExt(Path) = '' then
    Path := Path + '.md';
  SaveTo(Path);
  if SameText(FDoc.FilePath, Path) then
  begin
    NoteRecent(FSettings, Path);
    PersistSettings;
  end;
  { relative images and links resolve against the new folder }
  FRendered := NotRendered;
  if (not FEditing) or FSplit then
    RefreshView;
  Result := True;
end;

procedure TMainForm.SaveClick(Sender: TObject);
begin
  if FDoc.FilePath = '' then
    SaveAs
  else
    SaveTo(FDoc.FilePath);
end;

{ ---- PDF ----

  The page view makes the PDF, so the PDF is the page as View shows it, in
  the light colors. It is made in steps, each one started when the one
  before reports back: the page is brought up to date, its pictures finish
  loading, the page view writes the PDF to a temporary file, and that file
  is copied to where the user asked for it. }

procedure TMainForm.SavePdf;
var
  Dest: string;
  Dlg: TSaveDialog;
begin
  if FPdfBusy then
    Exit;
  if not FWebReady then
  begin
    MessageDlg('The page view is not available, so a PDF cannot be made.', mtError, [mbOK], 0);
    Exit;
  end;
  { the PDF is of the saved file }
  if FDoc.FilePath = '' then
  begin
    if not SaveAs then
      Exit;
  end
  else if IsDirty(True) then
  begin
    if MessageDlg('The PDF is made from the saved file.'#13#10#13#10'Save the changes to ' +
      ExtractFileName(FDoc.FilePath) + ' first?', mtConfirmation, [mbYes, mbCancel], 0) <> mrYes then
      Exit;
    SaveTo(FDoc.FilePath);
  end;
  if (FDoc.FilePath = '') or IsDirty(True) then
    Exit;

  Dlg := TSaveDialog.Create(Self);
  try
    Dlg.Title := 'Save as PDF';
    Dlg.Filter := 'PDF (*.pdf)|*.pdf';
    Dlg.DefaultExt := 'pdf';
    Dlg.Options := [ofOverwritePrompt, ofPathMustExist, ofHideReadOnly, ofEnableSizing];
    Dlg.InitialDir := ExtractFilePath(FDoc.FilePath);
    Dlg.FileName := ChangeFileExt(ExtractFileName(FDoc.FilePath), '.pdf');
    if not Dlg.Execute then
      Exit;
    Dest := Dlg.FileName;
  finally
    Dlg.Free;
  end;
  if ExtractFileExt(Dest) = '' then
    Dest := Dest + '.pdf';

  FPdfDest := Dest;
  FPdfTemp := TPath.Combine(TPath.GetTempPath, 'NowYouSee\pdf-' + IntToStr(GetCurrentProcessId) + '-' +
    IntToStr(GetTickCount) + '.pdf');
  ForceDirectories(ExtractFilePath(FPdfTemp));
  FPdfBusy := True;
  Screen.Cursor := crHourGlass;
  if FPdfWatch = nil then
  begin
    FPdfWatch := TTimer.Create(Self);
    FPdfWatch.Interval := 60000;
    FPdfWatch.OnTimer := PdfWatchTick;
  end;
  FPdfWatch.Enabled := False;
  FPdfWatch.Enabled := True;
  { the page as the text is now. In Edit the page is not on screen, and
    stays that way. }
  FQuietRefresh := FEditing and not FSplit;
  try
    FKeepViewPlace := True;
    RefreshView;
  finally
    FQuietRefresh := False;
  end;
  if FNavigating then
    FPdfAfterNav := True
  else
    PdfWhenReady;
end;

{ Asks the page to say "pdf-ready" once its pictures have loaded, or failed
  to. It waits a moment first, so a new body sent just before is in place. }
procedure TMainForm.PdfWhenReady;
begin
  FView.ExecuteScript(
    'setTimeout(function(){var d=false;' +
    'function go(){if(d)return;d=true;window.chrome.webview.postMessage("pdf-ready");}' +
    'var im=[].slice.call(document.images).filter(function(i){return !i.complete;});' +
    'var n=im.length;if(!n){go();return;}' +
    'function t(){if(--n<=0)go();}' +
    'im.forEach(function(i){i.addEventListener("load",t);i.addEventListener("error",t);});' +
    'setTimeout(go,15000);},100);');
end;

{ Letter paper, with the colors behind code and tables, and no header or
  footer. The sizes are in inches. }
procedure TMainForm.PdfPrint;
var
  Settings: ICoreWebView2PrintSettings;
begin
  if not FPdfBusy then
    Exit;
  Settings := FView.CreatePrintSettings;
  if Settings <> nil then
  begin
    Settings.Set_ShouldPrintBackgrounds(1);
    Settings.Set_ShouldPrintHeaderAndFooter(0);
    Settings.Set_PageWidth(8.5);
    Settings.Set_PageHeight(11);
    Settings.Set_MarginTop(0.7);
    Settings.Set_MarginBottom(0.7);
    Settings.Set_MarginLeft(0.75);
    Settings.Set_MarginRight(0.75);
  end;
  if not FView.PrintToPDF(FPdfTemp, Settings) then
    PdfDone(False, 'The page view could not start the PDF.');
end;

procedure TMainForm.PdfCompleted(Sender: TCustomEdgeBrowser; ErrorCode: HRESULT; IsSuccessful: Boolean);
begin
  if IsSuccessful then
    PdfDone(True, '')
  else
    PdfDone(False, 'The page view could not write the PDF.');
end;

procedure TMainForm.PdfWatchTick(Sender: TObject);
begin
  PdfDone(False, 'It took too long.');
end;

procedure TMainForm.PdfDone(Ok: Boolean; const Why: string);
var
  Dest, Reason: string;
begin
  if not FPdfBusy then
    Exit;
  FPdfBusy := False;
  FPdfAfterNav := False;
  FPdfWatch.Enabled := False;
  Screen.Cursor := crDefault;
  Dest := FPdfDest;
  Reason := Why;
  if Ok and not CopyFile(PChar(FPdfTemp), PChar(Dest), False) then
  begin
    Ok := False;
    Reason := SysErrorMessage(GetLastError) + #13#10#13#10 +
      'If ' + ExtractFileName(Dest) + ' is open in another program, close it and try again.';
  end;
  System.SysUtils.DeleteFile(FPdfTemp);
  if not Ok then
  begin
    MessageDlg('The PDF could not be made.'#13#10#13#10 + Reason, mtError, [mbOK], 0);
    Exit;
  end;
  if MessageDlg('Saved ' + Dest + #13#10#13#10'Open it?', mtInformation, [mbYes, mbNo], 0) = mrYes then
    ShellExecute(Handle, 'open', PChar(Dest), nil, nil, SW_SHOWNORMAL);
end;

procedure TMainForm.PdfClick(Sender: TObject);
begin
  SavePdf;
end;

procedure TMainForm.ReplaceSelection(const Text: string; CaretBack: Integer);
begin
  FEditor.SelText := Text;
  if (CaretBack > 0) and (FEditor.CaretX > CaretBack) then
    FEditor.CaretX := FEditor.CaretX - CaretBack;
  FEditor.SetFocus;
end;

{ Block marks work on whole lines: every line the selection touches, or the
  caret's line. The edit goes in through SelText so one undo takes it back. }
procedure TMainForm.PrefixSelection(const Prefix: string);
var
  Lines: TNysLines;
  First, Last, I, X, OldLen: Integer;
  HadSel: Boolean;
  Text: string;
begin
  if LineCount = 0 then
  begin
    FEditor.SelText := Prefix;
    FEditor.SetFocus;
    Exit;
  end;
  HadSel := FEditor.SelAvail;
  if HadSel then
  begin
    First := FEditor.BlockBegin.Line;
    Last := FEditor.BlockEnd.Line;
    { a selection that ends at the start of a line does not include it }
    if (Last > First) and (FEditor.BlockEnd.Char <= 1) then
      Dec(Last);
  end
  else
  begin
    First := FEditor.CaretY;
    Last := First;
  end;
  if (First < 1) or (Last > LineCount) or (Last < First) then
    Exit;
  X := FEditor.CaretX;
  SetLength(Lines, Last - First + 1);
  for I := 0 to High(Lines) do
    Lines[I] := FEditor.Lines[First - 1 + I];
  OldLen := Length(Lines[0]);
  ApplyLinePrefix(Lines, Prefix);
  Text := '';
  for I := 0 to High(Lines) do
  begin
    if I > 0 then
      Text := Text + sLineBreak;
    Text := Text + Lines[I];
  end;
  FEditor.SetCaretAndSelection(BufferCoord(1, First), BufferCoord(1, First),
    BufferCoord(Length(FEditor.Lines[Last - 1]) + 1, Last));
  FEditor.SelText := Text;
  if HadSel then
    { keep the lines selected, so the next button works on the same block }
    FEditor.SetCaretAndSelection(BufferCoord(Length(Lines[High(Lines)]) + 1, Last),
      BufferCoord(1, First), BufferCoord(Length(Lines[High(Lines)]) + 1, Last))
  else
  begin
    X := X + Length(Lines[0]) - OldLen;
    if X < 1 then
      X := 1;
    FEditor.CaretXY := BufferCoord(X, First);
  end;
  FEditor.SetFocus;
end;

{ Where the selection starts and ends, in that order. Both are the caret
  when nothing is selected. }
procedure TMainForm.SelectionEnds(out First, Last: TBufferCoord);
begin
  if FEditor.SelAvail then
  begin
    First := FEditor.BlockBegin;
    Last := FEditor.BlockEnd;
  end
  else
  begin
    First := FEditor.CaretXY;
    Last := First;
  end;
end;

{ Bold, italic, strikethrough, inline code. The button puts the mark on, and
  takes it off when it is already there. The words stay selected, so a
  second button, or the same one again, works on them. }
procedure TMainForm.ToggleInlineMark(const Mark: string);
var
  First, Last, SelA, SelB: TBufferCoord;
  Before, After, Text: string;
  TakeBefore, TakeAfter, SelFrom, SelLen: Integer;
begin
  SelectionEnds(First, Last);
  Before := '';
  After := '';
  if (First.Line >= 1) and (Last.Line <= LineCount) then
  begin
    Before := Copy(FEditor.Lines[First.Line - 1], 1, First.Char - 1);
    After := Copy(FEditor.Lines[Last.Line - 1], Last.Char, MaxInt);
  end;
  Text := ToggleInline(FEditor.SelText, Before, After, Mark, TakeBefore, TakeAfter, SelFrom, SelLen);
  Dec(First.Char, TakeBefore);
  Inc(Last.Char, TakeAfter);
  FEditor.SetCaretAndSelection(Last, First, Last);
  FEditor.SelText := Text;
  if (Pos(#13, Text) = 0) and (Pos(#10, Text) = 0) then
  begin
    SelA := BufferCoord(First.Char + SelFrom, First.Line);
    SelB := BufferCoord(First.Char + SelFrom + SelLen, First.Line);
    FEditor.SetCaretAndSelection(SelB, SelA, SelB);
  end;
  FEditor.SetFocus;
end;

{ Code fence, table, rule: on lines of their own, wherever the caret was.
  SelectSecondLine selects the second line of Body, which is the word to
  type over in an empty code fence. }
procedure TMainForm.InsertBlock(const Body: string; SelectSecondLine: Boolean);
var
  First, Last: TBufferCoord;
  Before, After: string;
  PrevBlank, NextBlank: Boolean;
  Lead, Line: Integer;
begin
  SelectionEnds(First, Last);
  Before := '';
  After := '';
  PrevBlank := True;
  NextBlank := True;
  if (First.Line >= 1) and (Last.Line <= LineCount) then
  begin
    Before := Copy(FEditor.Lines[First.Line - 1], 1, First.Char - 1);
    After := Copy(FEditor.Lines[Last.Line - 1], Last.Char, MaxInt);
    PrevBlank := (First.Line <= 1) or (Trim(FEditor.Lines[First.Line - 2]) = '');
    NextBlank := (Last.Line >= LineCount) or (Trim(FEditor.Lines[Last.Line]) = '');
  end;
  FEditor.SelText := BlockInsert(Body, Before, After, PrevBlank, NextBlank, Lead);
  if SelectSecondLine then
  begin
    Line := First.Line + Lead + 1;
    if (Line >= 1) and (Line <= LineCount) then
      FEditor.SetCaretAndSelection(BufferCoord(Length(FEditor.Lines[Line - 1]) + 1, Line),
        BufferCoord(1, Line), BufferCoord(Length(FEditor.Lines[Line - 1]) + 1, Line));
  end;
  FEditor.SetFocus;
end;

procedure TMainForm.UndoClick(Sender: TObject);
begin
  FEditor.Undo;
  FEditor.SetFocus;
end;

procedure TMainForm.RedoClick(Sender: TObject);
begin
  FEditor.Redo;
  FEditor.SetFocus;
end;

procedure TMainForm.FormatClick(Sender: TObject);
var
  Which: Integer;
  Selected: string;
begin
  if not (Sender is TSpeedButton) then
    Exit;
  Which := TSpeedButton(Sender).Tag;
  Selected := FEditor.SelText;
  case Which of
    0: PrefixSelection('# ');
    1: PrefixSelection('## ');
    2: PrefixSelection('### ');
    3: ToggleInlineMark('**');
    4: ToggleInlineMark('*');
    5: ToggleInlineMark('~~');
    6: ToggleInlineMark('`');
    7: ReplaceSelection(LinkText(Selected, False), 1);
    8: ReplaceSelection(LinkText(Selected, True), 1);
    9: PrefixSelection('> ');
    10: PrefixSelection('- ');
    11: PrefixSelection('1. ');
    12: PrefixSelection('- [ ] ');
    13: InsertBlock(FenceBlock(Selected), Selected = '');
    14: InsertBlock(TableSkeleton, False);
    15: InsertBlock(RuleText, False);
  end;
end;

function TMainForm.FindOptions: TSynSearchOptions;
begin
  Result := [];
  if BtnFindCase.Down then
    Include(Result, ssoMatchCase);
end;

{ Ctrl+F in Edit. In View the page has its own find. }
procedure TMainForm.OpenFind;
var
  Sel: string;
begin
  if not FEditing then
    Exit;
  FFindOpen := True;
  ShowMode;
  Sel := FEditor.SelText;
  if (Sel <> '') and (Pos(#13, Sel) = 0) and (Pos(#10, Sel) = 0) then
    EdFind.Text := Sel;
  LblFind.Caption := '';
  EdFind.SetFocus;
  EdFind.SelectAll;
end;

procedure TMainForm.CloseFind;
begin
  FFindOpen := False;
  ShowMode;
  if FEditing then
    FEditor.SetFocus;
end;

{ The next match after the selection, or the one before it. At the end of
  the text the search goes round to the other end. }
procedure TMainForm.DoFind(Backwards: Boolean);
var
  Opts: TSynSearchOptions;
  First, Last, DocStart, DocEnd: TBufferCoord;
  Found: Integer;
  Wrapped: Boolean;
begin
  if (not FEditing) or (EdFind.Text = '') or (LineCount = 0) then
    Exit;
  Opts := FindOptions;
  if Backwards then
    Include(Opts, ssoBackwards);
  SelectionEnds(First, Last);
  DocStart := BufferCoord(1, 1);
  DocEnd := BufferCoord(Length(FEditor.Lines[LineCount - 1]) + 1, LineCount);
  if Backwards then
    Found := FEditor.SearchReplace(EdFind.Text, '', Opts, DocStart, First)
  else
    Found := FEditor.SearchReplace(EdFind.Text, '', Opts, Last, DocEnd);
  Wrapped := Found = 0;
  if Wrapped then
    Found := FEditor.SearchReplace(EdFind.Text, '', Opts, DocStart, DocEnd);
  if Found = 0 then
    LblFind.Caption := 'Not found'
  else if Wrapped then
    LblFind.Caption := 'Started again from the other end'
  else
    LblFind.Caption := '';
end;

procedure TMainForm.FindNextClick(Sender: TObject);
begin
  DoFind(False);
end;

procedure TMainForm.FindPrevClick(Sender: TObject);
begin
  DoFind(True);
end;

{ Replaces the match that is selected, then goes to the next one. With no
  match selected it only finds the first. }
procedure TMainForm.ReplaceClick(Sender: TObject);
var
  Sel: string;
  IsMatch: Boolean;
begin
  if (not FEditing) or (EdFind.Text = '') then
    Exit;
  Sel := FEditor.SelText;
  if BtnFindCase.Down then
    IsMatch := Sel = EdFind.Text
  else
    IsMatch := SameText(Sel, EdFind.Text);
  if IsMatch then
    FEditor.SelText := EdReplace.Text;
  DoFind(False);
end;

procedure TMainForm.ReplaceAllClick(Sender: TObject);
var
  Count: Integer;
begin
  if (not FEditing) or (EdFind.Text = '') or (LineCount = 0) then
    Exit;
  Count := FEditor.SearchReplace(EdFind.Text, EdReplace.Text,
    FindOptions + [ssoReplaceAll, ssoEntireScope]);
  if Count = 0 then
    LblFind.Caption := 'Not found'
  else
    LblFind.Caption := IntToStr(Count) + ' replaced';
end;

procedure TMainForm.FindCloseClick(Sender: TObject);
begin
  CloseFind;
end;

procedure TMainForm.FindChange(Sender: TObject);
begin
  LblFind.Caption := '';
end;

{ Enter in the find box goes to the next match, Shift+Enter to the one
  before. Enter in the replace box replaces. Esc is in IsShortCut. }
procedure TMainForm.FindKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key <> VK_RETURN then
    Exit;
  Key := 0;
  if Sender = EdReplace then
    ReplaceClick(Sender)
  else
    DoFind(ssShift in Shift);
end;

procedure TMainForm.FindKeyPress(Sender: TObject; var Key: Char);
begin
  { no beep for Enter }
  if Key = #13 then
    Key := #0;
end;

function IntersectsAnyMonitor(const R: TRect): Boolean;
var
  I: Integer;
  M: TRect;
begin
  Result := False;
  for I := 0 to Screen.MonitorCount - 1 do
  begin
    M := Screen.Monitors[I].BoundsRect;
    if (R.Left < M.Right) and (R.Right > M.Left) and
       (R.Top < M.Bottom) and (R.Bottom > M.Top) then
    begin
      Result := True;
      Exit;
    end;
  end;
end;

procedure TMainForm.ApplySavedWindow;
var
  R: TRect;
begin
  FNormalBounds := BoundsRect;
  FWasMaximized := False;
  if not FSettings.HasWindow then
    Exit;
  R := Rect(FSettings.WindowLeft, FSettings.WindowTop,
    FSettings.WindowLeft + FSettings.WindowWidth,
    FSettings.WindowTop + FSettings.WindowHeight);
  if not IntersectsAnyMonitor(R) then
    Exit;
  Position := poDesigned;
  SetBounds(R.Left, R.Top, FSettings.WindowWidth, FSettings.WindowHeight);
  FNormalBounds := BoundsRect;
  FWasMaximized := FSettings.WindowMaximized;
  if FSettings.WindowMaximized then
    WindowState := wsMaximized;
end;

procedure TMainForm.CaptureWindowSettings;
var
  R: TRect;
begin
  if (WindowState = wsNormal) and FTrackBounds then
    R := BoundsRect
  else
    R := FNormalBounds;
  if (R.Right <= R.Left) or (R.Bottom <= R.Top) then
    Exit;
  FSettings.WindowLeft := R.Left;
  FSettings.WindowTop := R.Top;
  FSettings.WindowWidth := R.Right - R.Left;
  FSettings.WindowHeight := R.Bottom - R.Top;
  FSettings.WindowMaximized := FWasMaximized or (WindowState = wsMaximized);
  FSettings.HasWindow := True;
end;

procedure TMainForm.PersistSettings;
begin
  CaptureWindowSettings;
  SaveSettings(FSettings);
end;

procedure TMainForm.FormResize(Sender: TObject);
begin
  if not FTrackBounds then
    Exit;
  if WindowState = wsNormal then
  begin
    FNormalBounds := BoundsRect;
    FWasMaximized := False;
  end
  else if WindowState = wsMaximized then
    FWasMaximized := True;
end;

procedure TMainForm.FormCreate(Sender: TObject);
var
  Loaded: Boolean;
begin
  FDoc := TNysDocument.Create;
  FDoc.LineEnding := sLineBreak;
  FHistory := TStringList.Create;
  FHistPos := -1;
  FViewTop := 1;
  FCaretLine := 1;
  FCaretCol := 1;
  FTopLine := 1;
  FRendered := NotRendered;
  DeleteOldPreviews;
  if not TryLoadSettings(FSettings) then
  begin
    FSettings := DefaultSettings;
    if WindowsAppsUseDark then
      FSettings.Theme := tkDark;
    SaveSettings(FSettings);
  end;

  ApplySavedWindow;
  CreateViewAndEditor;
  Bar.Top := 0;
  AssignIcons;
  ApplyChrome;
  LayoutHost;
  DragAcceptFiles(Handle, True);

  Loaded := False;
  if (ParamCount >= 1) and FileExists(ParamStr(1)) then
    try
      OpenFile(ParamStr(1));
      Loaded := True;
    except
      on E: Exception do
        Application.ShowException(E);
    end;
  if not Loaded then
  begin
    FLoading := True;
    try
      FEditor.Text := '';
    finally
      FLoading := False;
    end;
    MarkClean;
    NoteDiskState;
    UpdateStatus;
  end;
  UpdateOutline;
  FWatch := TTimer.Create(Self);
  FWatch.Interval := 1000;
  FWatch.OnTimer := WatchTick;
  FTrackBounds := True;
end;

procedure TMainForm.FormDestroy(Sender: TObject);
begin
  { the rendered copies of the document do not stay in %TEMP% }
  if (FPreviewFile <> '') and FileExists(FPreviewFile) then
    System.SysUtils.DeleteFile(FPreviewFile);
  if (FDeleteAfterNav <> '') and FileExists(FDeleteAfterNav) then
    System.SysUtils.DeleteFile(FDeleteAfterNav);
  FHistory.Free;
  FDoc.Free;
end;

procedure TMainForm.FormCloseQuery(Sender: TObject; var CanClose: Boolean);
begin
  CanClose := ConfirmDiscard;
  if CanClose then
    PersistSettings;
end;

{ Which modifier keys are down. When the page has the focus the keys went to
  the WebView2 process, and GetKeyState in this thread does not see them,
  so the hardware state is asked as well. }
function ModifiersDown: TShiftState;

  function Down(Key: Integer): Boolean;
  begin
    Result := (GetKeyState(Key) < 0) or (GetAsyncKeyState(Key) < 0);
  end;

begin
  Result := [];
  if Down(VK_CONTROL) then
    Include(Result, ssCtrl);
  if Down(VK_SHIFT) then
    Include(Result, ssShift);
  if Down(VK_MENU) then
    Include(Result, ssAlt);
end;

{ Shortcuts go through IsShortCut, not KeyDown: the VCL asks it for keys
  typed in the editor, and TEdgeBrowser asks it for keys typed in the page.
  KeyPreview never sees the keys the page has.

  The action runs from the message queue, after this call has returned.
  When the key came from the page we are inside a WebView2 event, and
  TEdgeBrowser.ExecuteScript waits for its answer, which cannot arrive
  until that event is over. Running the action here would wait forever. }
function TMainForm.IsShortCut(var Message: TWMKey): Boolean;
var
  Shift: TShiftState;
  Action: Integer;
begin
  Shift := ModifiersDown;
  Action := 0;
  if (Shift = [ssCtrl]) and (Message.CharCode = Ord('S')) then
    Action := 1
  else if (Shift = [ssCtrl, ssShift]) and (Message.CharCode = Ord('S')) then
    Action := 2
  else if (Shift = [ssCtrl]) and (Message.CharCode = Ord('O')) then
    Action := 3
  else if (Shift = [ssCtrl]) and (Message.CharCode = Ord('E')) then
    Action := 4
  else if (Shift = [ssCtrl, ssShift]) and (Message.CharCode = Ord('E')) then
    Action := 14
  else if (Shift = [ssCtrl, ssShift]) and (Message.CharCode = Ord('O')) then
    Action := 17
  else if (Shift = [ssAlt]) and (Message.CharCode = VK_LEFT) then
    Action := 15
  else if (Shift = [ssAlt]) and (Message.CharCode = VK_RIGHT) then
    Action := 16
  else if (Shift = [ssCtrl]) and (Message.CharCode = Ord('P')) then
    Action := 18
  else if (Shift = [ssCtrl]) and (Message.CharCode = Ord('N')) then
    Action := 5
  else if (Shift = [ssCtrl]) and ((Message.CharCode = Ord('0')) or (Message.CharCode = VK_NUMPAD0)) then
    Action := 10
  else if (Shift = []) and (Message.CharCode = VK_F1) then
    Action := 11
  else if FEditing then
  begin
    { Find belongs to Edit. In View these keys go on to the page, which has
      its own find. }
    if (Shift = [ssCtrl]) and ((Message.CharCode = Ord('F')) or (Message.CharCode = Ord('H'))) then
      Action := 6
    else if (Message.CharCode = VK_F3) and (Shift = []) and (EdFind.Text <> '') then
      Action := 7
    else if (Message.CharCode = VK_F3) and (Shift = [ssShift]) and (EdFind.Text <> '') then
      Action := 8
    else if (Message.CharCode = VK_ESCAPE) and (Shift = []) and FFindOpen then
      Action := 9
    else if (Shift = [ssCtrl]) and (Message.CharCode = Ord('B')) then
      Action := 12
    else if (Shift = [ssCtrl]) and (Message.CharCode = Ord('I')) then
      Action := 13;
  end;
  if Action = 0 then
  begin
    Result := inherited IsShortCut(Message);
    Exit;
  end;
  Result := True;
  TThread.ForceQueue(nil,
    procedure
    begin
      case Action of
        1: SaveClick(nil);
        2: SaveAs;
        3: OpenClick(nil);
        4: ToggleMode;
        5: NewFile;
        6: OpenFind;
        7: DoFind(False);
        8: DoFind(True);
        9: CloseFind;
        10: SetZoom(100, True);
        11: ShowGuide;
        12: if FEditing then FormatClick(BtnBold);
        13: if FEditing then FormatClick(BtnItalic);
        14: ToggleSplit;
        15: GoHistory(-1);
        16: GoHistory(1);
        17: ToggleOutline;
        18: SavePdf;
      end;
    end);
end;

procedure TMainForm.WMDropFiles(var Msg: TWMDropFiles);
var
  Name: array[0..MAX_PATH] of Char;
begin
  if DragQueryFile(Msg.Drop, 0, Name, MAX_PATH) > 0 then
  begin
    if ConfirmDiscard then
      OpenFile(Name);
  end;
  DragFinish(Msg.Drop);
end;

end.
