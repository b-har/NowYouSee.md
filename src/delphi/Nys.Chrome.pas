unit Nys.Chrome;

{ The look of the shell: the light and dark palettes, and how a toolbar
  button is drawn.

  TSpeedButton here is an interposer. The form file still says TSpeedButton,
  so the form opens in the IDE with no package installed. At runtime every
  speed button on a form that lists this unit after Vcl.Buttons is drawn by
  Paint below: a rounded face with a thin border, like the buttons in
  TrackMender.

  A button can show an icon. The icons are the PNG files in the icons
  folder, compiled into the program by Nys.Icons.rc. Each is one flat shape
  on a transparent background, and is drawn in the color of the button's
  text, so the same file serves the light and the dark theme. }

interface

uses
  Winapi.Windows,
  Winapi.Messages,
  System.Classes,
  Vcl.Graphics,
  Vcl.Controls,
  Vcl.Buttons;

type
  TNysPalette = record
    Dark: Boolean;
    { window and panels }
    Window: TColor;
    Panel: TColor;
    Border: TColor;
    Text: TColor;
    Muted: TColor;
    Dirty: TColor;
    { buttons }
    BtnFace: TColor;
    BtnBorder: TColor;
    BtnHotFace: TColor;
    BtnHotBorder: TColor;
    BtnDownFace: TColor;
    BtnOnFace: TColor;
    BtnOnBorder: TColor;
    BtnOffText: TColor;
    { editor }
    Editor: TColor;
    EditorText: TColor;
    ActiveLine: TColor;
    Gutter: TColor;
    Marker: TColor;
    CodeBack: TColor;
    Selection: TColor;
  end;

  TSpeedButton = class(Vcl.Buttons.TSpeedButton)
  private
    FHot: Boolean;
    FIconName: string;
    FIconSize: Integer;
    procedure SetIconName(const Value: string);
    procedure SetIconSize(Value: Integer);
    procedure CMMouseEnter(var Message: TMessage); message CM_MOUSEENTER;
    procedure CMMouseLeave(var Message: TMessage); message CM_MOUSELEAVE;
  protected
    procedure Paint; override;
  public
    constructor Create(AOwner: TComponent); override;
    { The icon's name: "save" is the resource ICON_SAVE, from icons\save.png.
      With a caption as well, the icon is drawn to the left of it. }
    property IconName: string read FIconName write SetIconName;
    { Width and height of the icon, in pixels at 96 dpi. }
    property IconSize: Integer read FIconSize write SetIconSize;
  end;

{ Is there an icon of this name in the program? }
function HasIcon(const Name: string): Boolean;

function LightPalette: TNysPalette;
function DarkPalette: TNysPalette;

var
  { The palette the buttons paint with. The form sets it, then invalidates. }
  ChromePalette: TNysPalette;

implementation

uses
  Winapi.ActiveX,
  System.SysUtils,
  System.Generics.Collections,
  Winapi.GDIPAPI,
  Winapi.GDIPOBJ;

type
  { A decoded icon. GDI+ reads from the stream for as long as the bitmap
    lives, so the two are kept together. }
  TIcon = class
    Stream: IStream;
    Bitmap: TGPBitmap;
    destructor Destroy; override;
  end;

var
  Icons: TObjectDictionary<string, TIcon>;

destructor TIcon.Destroy;
begin
  Bitmap.Free;
  Stream := nil;
  inherited;
end;

function IconResource(const Name: string): string;
begin
  Result := 'ICON_' + UpperCase(Name);
end;

function HasIcon(const Name: string): Boolean;
begin
  Result := (Name <> '') and
    (FindResource(HInstance, PChar(IconResource(Name)), RT_RCDATA) <> 0);
end;

{ The icon, decoded once and kept. Nil when there is none of that name. }
function FindIcon(const Name: string): TGPBitmap;
var
  Icon: TIcon;
  Res: TResourceStream;
  Mem: TMemoryStream;
begin
  Result := nil;
  if Name = '' then
    Exit;
  if Icons = nil then
    Icons := TObjectDictionary<string, TIcon>.Create([doOwnsValues]);
  if Icons.TryGetValue(Name, Icon) then
  begin
    Result := Icon.Bitmap;
    Exit;
  end;
  if not HasIcon(Name) then
    Exit;
  Mem := TMemoryStream.Create;
  Res := TResourceStream.Create(HInstance, IconResource(Name), RT_RCDATA);
  try
    Mem.CopyFrom(Res, 0);
    Mem.Position := 0;
  finally
    Res.Free;
  end;
  Icon := TIcon.Create;
  Icon.Stream := TStreamAdapter.Create(Mem, soOwned);
  Icon.Bitmap := TGPBitmap.Create(Icon.Stream);
  Icons.Add(Name, Icon);
  Result := Icon.Bitmap;
end;

{ Draws the icon into the square at X, Y in one flat color. The picture
  gives the shape through its transparency; its own color is ignored. }
procedure DrawIcon(G: TGPGraphics; Bitmap: TGPBitmap; X, Y, Size: Integer; Color: TColor);
var
  Attr: TGPImageAttributes;
  M: TColorMatrix;
  C: Cardinal;
begin
  C := ColorToRGB(Color);
  FillChar(M, SizeOf(M), 0);
  M[3, 3] := 1;                      { transparency as it is }
  M[4, 0] := GetRValue(C) / 255;     { every pixel gets the one color }
  M[4, 1] := GetGValue(C) / 255;
  M[4, 2] := GetBValue(C) / 255;
  M[4, 4] := 1;
  Attr := TGPImageAttributes.Create;
  try
    Attr.SetColorMatrix(M);
    G.SetInterpolationMode(InterpolationModeHighQualityBicubic);
    G.SetPixelOffsetMode(PixelOffsetModeHighQuality);
    G.DrawImage(Bitmap, MakeRect(X, Y, Size, Size), 0, 0,
      Integer(Bitmap.GetWidth), Integer(Bitmap.GetHeight), UnitPixel, Attr);
  finally
    Attr.Free;
  end;
end;

function LightPalette: TNysPalette;
begin
  Result.Dark := False;
  Result.Window := RGB(240, 240, 240);
  Result.Panel := RGB(246, 246, 246);
  Result.Border := RGB(204, 204, 204);
  Result.Text := RGB(27, 27, 27);
  Result.Muted := RGB(96, 96, 96);
  Result.Dirty := RGB(180, 83, 9);
  Result.BtnFace := RGB(253, 253, 253);
  Result.BtnBorder := RGB(204, 204, 204);
  Result.BtnHotFace := RGB(229, 241, 251);
  Result.BtnHotBorder := RGB(0, 120, 212);
  Result.BtnDownFace := RGB(204, 228, 247);
  Result.BtnOnFace := RGB(204, 228, 247);
  Result.BtnOnBorder := RGB(0, 120, 212);
  Result.BtnOffText := RGB(160, 160, 160);
  Result.Editor := RGB(255, 255, 255);
  Result.EditorText := RGB(0, 0, 0);
  Result.ActiveLine := RGB(245, 248, 252);
  Result.Gutter := RGB(246, 246, 246);
  Result.Marker := RGB(0, 84, 210);
  Result.CodeBack := RGB(236, 239, 243);
  Result.Selection := RGB(173, 214, 255);
end;

function DarkPalette: TNysPalette;
begin
  Result.Dark := True;
  Result.Window := RGB(32, 32, 32);
  Result.Panel := RGB(39, 39, 39);
  Result.Border := RGB(64, 64, 64);
  Result.Text := RGB(240, 240, 240);
  Result.Muted := RGB(166, 166, 166);
  Result.Dirty := RGB(240, 170, 90);
  Result.BtnFace := RGB(51, 51, 51);
  Result.BtnBorder := RGB(74, 74, 74);
  Result.BtnHotFace := RGB(60, 66, 74);
  Result.BtnHotBorder := RGB(76, 163, 240);
  Result.BtnDownFace := RGB(38, 66, 96);
  Result.BtnOnFace := RGB(38, 66, 96);
  Result.BtnOnBorder := RGB(76, 163, 240);
  Result.BtnOffText := RGB(112, 112, 112);
  Result.Editor := RGB(30, 30, 30);
  Result.EditorText := RGB(232, 232, 232);
  Result.ActiveLine := RGB(38, 40, 44);
  Result.Gutter := RGB(36, 36, 36);
  Result.Marker := RGB(108, 182, 255);
  Result.CodeBack := RGB(48, 50, 54);
  Result.Selection := RGB(38, 79, 120);
end;

function GdipColor(Color: TColor): Cardinal;
var
  C: Cardinal;
begin
  C := ColorToRGB(Color);
  Result := MakeColor(255, GetRValue(C), GetGValue(C), GetBValue(C));
end;

procedure RoundRectPath(Path: TGPGraphicsPath; X, Y, W, H, R: Single);
var
  D: Single;
begin
  D := R * 2;
  Path.AddArc(X, Y, D, D, 180, 90);
  Path.AddArc(X + W - D, Y, D, D, 270, 90);
  Path.AddArc(X + W - D, Y + H - D, D, D, 0, 90);
  Path.AddArc(X, Y + H - D, D, D, 90, 90);
  Path.CloseFigure;
end;

constructor TSpeedButton.Create(AOwner: TComponent);
begin
  inherited;
  FIconSize := 18;
end;

procedure TSpeedButton.SetIconName(const Value: string);
begin
  if Value <> FIconName then
  begin
    FIconName := Value;
    Invalidate;
  end;
end;

procedure TSpeedButton.SetIconSize(Value: Integer);
begin
  if Value <> FIconSize then
  begin
    FIconSize := Value;
    Invalidate;
  end;
end;

procedure TSpeedButton.CMMouseEnter(var Message: TMessage);
begin
  inherited;
  if not FHot then
  begin
    FHot := True;
    Invalidate;
  end;
end;

procedure TSpeedButton.CMMouseLeave(var Message: TMessage);
begin
  inherited;
  if FHot then
  begin
    FHot := False;
    Invalidate;
  end;
end;

procedure TSpeedButton.Paint;
var
  G: TGPGraphics;
  Path: TGPGraphicsPath;
  Brush: TGPSolidBrush;
  Pen: TGPPen;
  Face, Edge, Ink: TColor;
  R: TRect;
  Text: string;
  Icon: TGPBitmap;
  IconPx, Gap, TextW, Left: Integer;
begin
  Face := ChromePalette.BtnFace;
  Edge := ChromePalette.BtnBorder;
  Ink := Font.Color;
  if not Enabled then
    Ink := ChromePalette.BtnOffText
  else if FState = bsDown then
  begin
    Face := ChromePalette.BtnDownFace;
    Edge := ChromePalette.BtnOnBorder;
  end
  else if Down then
  begin
    Face := ChromePalette.BtnOnFace;
    Edge := ChromePalette.BtnOnBorder;
  end
  else if FHot then
  begin
    Face := ChromePalette.BtnHotFace;
    Edge := ChromePalette.BtnHotBorder;
  end;

  G := TGPGraphics.Create(Canvas.Handle);
  Path := TGPGraphicsPath.Create;
  Brush := TGPSolidBrush.Create(GdipColor(Face));
  Pen := TGPPen.Create(GdipColor(Edge), 1);
  try
    G.SetSmoothingMode(SmoothingModeAntiAlias);
    RoundRectPath(Path, 0.5, 0.5, Width - 1, Height - 1, MulDiv(4, CurrentPPI, 96));
    G.FillPath(Brush, Path);
    G.DrawPath(Pen, Path);

    { the icon, alone in the middle or to the left of the caption }
    Text := Caption;
    R := ClientRect;
    Canvas.Font := Font;
    Icon := FindIcon(FIconName);
    if Icon <> nil then
    begin
      IconPx := MulDiv(FIconSize, CurrentPPI, 96);
      if Text = '' then
        Left := (Width - IconPx) div 2
      else
      begin
        Gap := MulDiv(6, CurrentPPI, 96);
        TextW := Canvas.TextWidth(Text);
        Left := (Width - IconPx - Gap - TextW) div 2;
        R.Left := Left + IconPx + Gap;
        R.Right := R.Left + TextW;
      end;
      DrawIcon(G, Icon, Left, (Height - IconPx) div 2, IconPx, Ink);
    end;
  finally
    Pen.Free;
    Brush.Free;
    Path.Free;
    G.Free;
  end;

  if Text <> '' then
  begin
    Canvas.Font.Color := Ink;
    Canvas.Brush.Style := bsClear;
    DrawText(Canvas.Handle, PChar(Text), Length(Text), R,
      DT_CENTER or DT_VCENTER or DT_SINGLELINE or DT_NOPREFIX);
  end;
end;

initialization

finalization
  Icons.Free;

end.
