unit Nys.Render;

{ Markdown to a full HTML page. Uses the vendored GFM engine and stamps
  data-line on block tags so the view can scroll back to a source line.
  No VCL and no LCL. The HTML is a fragment plus one stylesheet.

  Three things the engine does not do are done here, around it:
  - front matter (the block between --- lines at the top of a file) is taken
    out of the text and shown as a box;
  - footnotes, [^1] in the text and [^1]: at the start of a line;
  - colors in code blocks, from Nys.CodeColor. }

interface

type
  TNysHeading = record
    Level: Integer;    { 1 to 6 }
    Line: Integer;     { 1-based line of the source }
    Title: string;
  end;
  TNysHeadings = array of TNysHeading;

function RenderMarkdownFragment(const Markdown: string): string;
function BuildPreviewPage(const Fragment, PageTitle, BaseHref, ThemeName: string): string;

{ The headings of the text, in order, for the outline. }
function MarkdownOutline(const Markdown: string): TNysHeadings;

{ S as a JSON string, quotes included. }
function JsonString(const S: string): string;

implementation

uses
  System.SysUtils,
  System.Classes,
  Nys.CodeColor,
  MarkdownProcessor,
  MarkdownUtils,
  MarkdownAST,
  MarkdownTextUtils,
  MarkdownHtmlRenderer,
  MarkdownCommonMark;

type
  TNysHtmlRenderer = class(TMarkdownHtmlRenderer)
  protected
    function LineAttr(Node: TMarkdownNode): string;
    procedure RenderBlockQuote(Node: TMarkdownNode; Entering: Boolean); override;
    procedure RenderList(Node: TMarkdownNode; Entering: Boolean); override;
    procedure RenderListItem(Node: TMarkdownNode; Entering: Boolean); override;
    procedure RenderParagraph(Node: TMarkdownNode; Entering: Boolean); override;
    procedure RenderHeading(Node: TMarkdownNode; Entering: Boolean); override;
    procedure RenderThematicBreak(Node: TMarkdownNode); override;
    procedure RenderCodeBlock(Node: TMarkdownNode); override;
    procedure RenderHtmlBlock(Node: TMarkdownNode); override;
    procedure RenderTable(Node: TMarkdownNode; Entering: Boolean); override;
  end;

  TNysMarkdown = class(TMarkdownGFM)
  protected
    function RenderDocument(ADocument: TMarkdownNode): string; override;
  end;

var
  { False while a footnote's own text is rendered: its line numbers are not
    lines of the document. }
  StampLines: Boolean = True;

function TNysHtmlRenderer.LineAttr(Node: TMarkdownNode): string;
begin
  if StampLines and (Node.StartLine > 0) then
    Result := ' data-line="' + IntToStr(Node.StartLine) + '"'
  else
    Result := '';
end;

procedure TNysHtmlRenderer.RenderBlockQuote(Node: TMarkdownNode; Entering: Boolean);
begin
  Cr;
  if Entering then
  begin
    Tag('<blockquote' + LineAttr(Node) + '>');
    Cr;
  end
  else
  begin
    Tag('</blockquote>');
    Cr;
  end;
end;

procedure TNysHtmlRenderer.RenderList(Node: TMarkdownNode; Entering: Boolean);
var
  TagName: string;
begin
  if Node.ListType = mltBullet then
    TagName := 'ul'
  else
    TagName := 'ol';
  Cr;
  if Entering then
  begin
    if (Node.ListType = mltOrdered) and (Node.ListStart <> 1) then
      Tag('<' + TagName + LineAttr(Node) + ' start="' + IntToStr(Node.ListStart) + '">')
    else
      Tag('<' + TagName + LineAttr(Node) + '>');
  end
  else
    Tag('</' + TagName + '>');
  Cr;
end;

procedure TNysHtmlRenderer.RenderListItem(Node: TMarkdownNode; Entering: Boolean);
begin
  if Entering then
    Tag('<li' + LineAttr(Node) + '>')
  else
  begin
    Tag('</li>');
    Cr;
  end;
end;

procedure TNysHtmlRenderer.RenderParagraph(Node: TMarkdownNode; Entering: Boolean);
var
  GrandParent: TMarkdownNode;
begin
  if Node.Parent <> nil then
  begin
    GrandParent := Node.Parent.Parent;
    if (GrandParent <> nil) and (GrandParent.Kind = nkList) and GrandParent.ListTight then
      Exit;
  end;
  if Entering then
  begin
    Cr;
    Tag('<p' + LineAttr(Node) + '>');
  end
  else
  begin
    Tag('</p>');
    Cr;
  end;
end;

procedure TNysHtmlRenderer.RenderHeading(Node: TMarkdownNode; Entering: Boolean);
var
  IdAttr: string;
begin
  if Entering then
  begin
    Cr;
    IdAttr := '';
    if Node.Id <> '' then
      IdAttr := ' id="' + EscapeHtml(Node.Id) + '"';
    Tag('<h' + IntToStr(Node.Level) + LineAttr(Node) + IdAttr + '>');
  end
  else
  begin
    Tag('</h' + IntToStr(Node.Level) + '>');
    Cr;
  end;
end;

procedure TNysHtmlRenderer.RenderThematicBreak(Node: TMarkdownNode);
begin
  Cr;
  Tag('<hr' + LineAttr(Node) + ' />');
  Cr;
end;

procedure TNysHtmlRenderer.RenderCodeBlock(Node: TMarkdownNode);
var
  Info, Colored: string;
  P: Integer;
begin
  if Assigned(CodeBlockEmitter) then
  begin
    inherited RenderCodeBlock(Node);
    Exit;
  end;
  Info := Node.Info;
  P := 1;
  while (P <= Length(Info)) and not CharInSet(Info[P], [' ', #9, #10, #13]) do
    Inc(P);
  Info := Copy(Info, 1, P - 1);
  Cr;
  if Info <> '' then
    Tag('<pre' + LineAttr(Node) + '><code class="language-' + EscapeHtml(Info) + '">')
  else
    Tag('<pre' + LineAttr(Node) + '><code>');
  if ColorCode(Info, Node.Literal, Colored) then
    Tag(Colored)
  else
    Esc(Node.Literal);
  Tag('</code></pre>');
  Cr;
end;

procedure TNysHtmlRenderer.RenderHtmlBlock(Node: TMarkdownNode);
begin
  Cr;
  Tag('<div' + LineAttr(Node) + '>');
  inherited RenderHtmlBlock(Node);
  Tag('</div>');
  Cr;
end;

procedure TNysHtmlRenderer.RenderTable(Node: TMarkdownNode; Entering: Boolean);
begin
  Cr;
  if Entering then
    Tag('<table' + LineAttr(Node) + '>')
  else
    Tag('</table>');
  Cr;
end;

function TNysMarkdown.RenderDocument(ADocument: TMarkdownNode): string;
var
  Renderer: TNysHtmlRenderer;
begin
  Renderer := TNysHtmlRenderer.Create;
  try
    Renderer.AllowUnsafe := AllowUnsafe;
    Renderer.TagFilter := mexTagFilter in Config.Extensions;
    Renderer.Mermaid := False;
    Renderer.Video := False;
    Result := Renderer.Render(ADocument);
  finally
    Renderer.Free;
  end;
end;

function HtmlEscape(const S: string): string;
begin
  Result := EscapeHtml(S);
end;

function JsonString(const S: string): string;
var
  B: TStringBuilder;
  I: Integer;
  C: Char;
begin
  B := TStringBuilder.Create(Length(S) + 32);
  try
    B.Append('"');
    for I := 1 to Length(S) do
    begin
      C := S[I];
      case C of
        '"': B.Append('\"');
        '\': B.Append('\\');
        #8: B.Append('\b');
        #9: B.Append('\t');
        #10: B.Append('\n');
        #12: B.Append('\f');
        #13: B.Append('\r');
      else
        { control characters, and the two line separators JSON text may not hold }
        if (C < ' ') or (C = #$2028) or (C = #$2029) then
          B.Append('\u').Append(IntToHex(Ord(C), 4))
        else
          B.Append(C);
      end;
    end;
    B.Append('"');
    Result := B.ToString;
  finally
    B.Free;
  end;
end;

function RenderPlain(const Markdown: string): string;
var
  Proc: TNysMarkdown;
begin
  Proc := TNysMarkdown.Create;
  try
    Proc.AllowUnsafe := False;
    { as github.com: > [!NOTE] boxes, and an id on every heading so that a
      link to #a-heading works }
    Proc.Config.Extensions := Proc.Config.Extensions + [mexAlerts, mexAutoHeadingIds];
    Result := Proc.Process(Markdown);
  finally
    Proc.Free;
  end;
end;

{ The lines of the text. Line breaks of any kind. }
procedure SplitLines(const Text: string; Lines: TStringList);
begin
  Lines.LineBreak := #10;
  Lines.Text := StringReplace(StringReplace(Text, #13#10, #10, [rfReplaceAll]), #13, #10, [rfReplaceAll]);
end;

{ Is this line the start or the end of a fenced code block? Fence receives
  the fence characters, so the closing line can be matched to the opening. }
function FenceOf(const Line: string): string;
var
  I, J: Integer;
begin
  Result := '';
  I := 1;
  while (I <= Length(Line)) and (I <= 3) and (Line[I] = ' ') do
    Inc(I);
  if (I > Length(Line)) or not CharInSet(Line[I], ['`', '~']) then
    Exit;
  J := I;
  while (J <= Length(Line)) and (Line[J] = Line[I]) do
    Inc(J);
  if J - I >= 3 then
    Result := Copy(Line, I, J - I);
end;

{ Walks the lines and tells, for each, whether it is inside a fenced code
  block (the fence lines included). }
procedure MarkFences(Lines: TStringList; var InCode: array of Boolean);
var
  I: Integer;
  Open, F: string;
begin
  Open := '';
  for I := 0 to Lines.Count - 1 do
  begin
    F := FenceOf(Lines[I]);
    if Open = '' then
    begin
      InCode[I] := F <> '';
      if F <> '' then
        Open := F;
    end
    else
    begin
      InCode[I] := True;
      if (F <> '') and (F[1] = Open[1]) and (Length(F) >= Length(Open)) and
         (Trim(Lines[I]) = F) then
        Open := '';
    end;
  end;
end;

{ Number of lines of front matter at the top, both --- lines included, or 0.
  It must open on the very first line, close with --- or ..., and its first
  line must look like "key:", so a page that merely starts with a rule is
  left alone. }
function FrontMatterLines(Lines: TStringList): Integer;
var
  I, P: Integer;
  First: string;
begin
  Result := 0;
  if (Lines.Count < 3) or (TrimRight(Lines[0]) <> '---') then
    Exit;
  First := Lines[1];
  P := 1;
  while (P <= Length(First)) and (CharInSet(First[P], ['A'..'Z', 'a'..'z', '0'..'9', '_', '-', '.', ' ']) or
    (First[P] > #127)) do
    Inc(P);
  if (P = 1) or (P > Length(First)) or (First[P] <> ':') or (First[1] = ' ') then
    Exit;
  for I := 2 to Lines.Count - 1 do
    if (TrimRight(Lines[I]) = '---') or (TrimRight(Lines[I]) = '...') then
    begin
      Result := I + 1;
      Exit;
    end;
end;

const
  { Stand in for a footnote reference while the engine runs. Private use
    characters: the engine passes them through untouched. }
  NoteOpen = #$E000;
  NoteClose = #$E001;

{ The label of a footnote definition at the start of Line, '' if there is
  none. Rest receives what follows "[^label]:". }
function NoteDefinition(const Line: string; out Rest: string): string;
var
  I, J: Integer;
begin
  Result := '';
  Rest := '';
  I := 1;
  while (I <= Length(Line)) and (I <= 3) and (Line[I] = ' ') do
    Inc(I);
  if Copy(Line, I, 2) <> '[^' then
    Exit;
  J := I + 2;
  while (J <= Length(Line)) and not CharInSet(Line[J], [']', ' ', #9]) do
    Inc(J);
  if (J > Length(Line)) or (Line[J] <> ']') or (J = I + 2) or (Copy(Line, J + 1, 1) <> ':') then
    Exit;
  Result := Copy(Line, I + 2, J - I - 2);
  Rest := TrimLeft(Copy(Line, J + 2, MaxInt));
end;

{ Replaces [^label] in Line by a stand-in, for every label in Labels. Order
  receives the labels in the order they are first used. Code spans are left
  alone. }
function MarkNoteRefs(const Line: string; Labels, Order: TStringList): string;
var
  B: TStringBuilder;
  I, J, N, Ticks, K: Integer;
  Lbl: string;
begin
  if Pos('[^', Line) = 0 then
  begin
    Result := Line;
    Exit;
  end;
  N := Length(Line);
  B := TStringBuilder.Create(N + 16);
  try
    I := 1;
    while I <= N do
    begin
      if Line[I] = '`' then
      begin
        { a code span runs to the next run of the same number of backticks }
        J := I;
        while (J <= N) and (Line[J] = '`') do
          Inc(J);
        Ticks := J - I;
        K := Pos(StringOfChar('`', Ticks), Line, J);
        if K = 0 then
          K := N + 1
        else
          K := K + Ticks;
        B.Append(Copy(Line, I, K - I));
        I := K;
      end
      else if (Line[I] = '[') and (I < N) and (Line[I + 1] = '^') then
      begin
        J := I + 2;
        while (J <= N) and not CharInSet(Line[J], [']', ' ', #9]) do
          Inc(J);
        Lbl := Copy(Line, I + 2, J - I - 2);
        if (J <= N) and (Line[J] = ']') and (Labels.IndexOf(Lbl) >= 0) then
        begin
          K := Order.IndexOf(Lbl);
          if K < 0 then
            K := Order.Add(Lbl);
          B.Append(NoteOpen).Append(IntToStr(K + 1)).Append(NoteClose);
          I := J + 1;
        end
        else
        begin
          B.Append(Line[I]);
          Inc(I);
        end;
      end
      else
      begin
        B.Append(Line[I]);
        Inc(I);
      end;
    end;
    Result := B.ToString;
  finally
    B.Free;
  end;
end;

{ Puts the links in place of the stand-ins. The first use of a note gets the
  id its footnote links back to. }
function PlaceNoteRefs(const Html: string; Count: Integer): string;
var
  B: TStringBuilder;
  I, J, N, Num: Integer;
  Seen: array of Boolean;
begin
  if Pos(NoteOpen, Html) = 0 then
  begin
    Result := Html;
    Exit;
  end;
  SetLength(Seen, Count + 1);
  N := Length(Html);
  B := TStringBuilder.Create(N + 256);
  try
    I := 1;
    while I <= N do
    begin
      if Html[I] = NoteOpen then
      begin
        J := I + 1;
        while (J <= N) and (Html[J] <> NoteClose) do
          Inc(J);
        Num := StrToIntDef(Copy(Html, I + 1, J - I - 1), 0);
        if (Num >= 1) and (Num <= Count) then
        begin
          B.Append('<sup class="fnref"><a href="#fn-').Append(Num).Append('"');
          if not Seen[Num] then
            B.Append(' id="fnref-').Append(Num).Append('"');
          Seen[Num] := True;
          B.Append('>').Append(Num).Append('</a></sup>');
        end;
        I := J + 1;
      end
      else
      begin
        B.Append(Html[I]);
        Inc(I);
      end;
    end;
    Result := B.ToString;
  finally
    B.Free;
  end;
end;

function RenderMarkdownFragment(const Markdown: string): string;
var
  Lines, Labels, Texts, Order: TStringList;
  InCode: array of Boolean;
  I, J, Front, K: Integer;
  Lbl, Rest, Box, Notes, Body, Colored, NoteHtml: string;
begin
  Lines := TStringList.Create;
  Labels := TStringList.Create;
  Texts := TStringList.Create;
  Order := TStringList.Create;
  try
    SplitLines(Markdown, Lines);

    { front matter: out of the text, into a box. Its lines stay, empty, so
      every other line keeps its number. }
    Box := '';
    Front := FrontMatterLines(Lines);
    if Front > 0 then
    begin
      Body := '';
      for I := 1 to Front - 2 do
        Body := Body + Lines[I] + #10;
      if not ColorCode('yaml', Body, Colored) then
        Colored := EscapeHtml(Body);
      Box := '<pre class="frontmatter" data-line="1"><code>' + Colored + '</code></pre>' + #10;
      for I := 0 to Front - 1 do
        Lines[I] := '';
    end;

    SetLength(InCode, Lines.Count + 1);
    MarkFences(Lines, InCode);

    { footnote definitions: "[^label]: text", and the indented lines after }
    I := 0;
    while I < Lines.Count do
    begin
      Lbl := '';
      if not InCode[I] then
        Lbl := NoteDefinition(Lines[I], Rest);
      if Lbl = '' then
      begin
        Inc(I);
        Continue;
      end;
      Lines[I] := '';
      J := I + 1;
      while (J < Lines.Count) and (Lines[J] <> '') and
        ((Copy(Lines[J], 1, 2) = '  ') or (Copy(Lines[J], 1, 1) = #9)) do
      begin
        Rest := Rest + #10 + TrimLeft(Lines[J]);
        Lines[J] := '';
        Inc(J);
      end;
      if Labels.IndexOf(Lbl) < 0 then
      begin
        Labels.Add(Lbl);
        Texts.Add(Rest);
      end;
      I := J;
    end;

    if Labels.Count > 0 then
    begin
      for I := 0 to Lines.Count - 1 do
        if not InCode[I] then
          Lines[I] := MarkNoteRefs(Lines[I], Labels, Order);
      { a note that a note refers to }
      for I := 0 to Texts.Count - 1 do
        Texts[I] := MarkNoteRefs(Texts[I], Labels, Order);
      { notes nobody refers to go last }
      for I := 0 to Labels.Count - 1 do
        if Order.IndexOf(Labels[I]) < 0 then
          Order.Add(Labels[I]);
    end;

    Body := '';
    for I := 0 to Lines.Count - 1 do
      Body := Body + Lines[I] + #10;
    Result := Box + RenderPlain(Body);

    if Labels.Count > 0 then
    begin
      Notes := '<section class="footnotes"><ol>' + #10;
      StampLines := False;
      try
        for I := 0 to Order.Count - 1 do
        begin
          K := Labels.IndexOf(Order[I]);
          NoteHtml := Trim(RenderPlain(Texts[K]));
          Rest := ' <a class="fnback" href="#fnref-' + IntToStr(I + 1) + '" title="Back to the text">&#8617;</a>';
          { the way back goes inside the last paragraph }
          if NoteHtml.EndsWith('</p>') then
            NoteHtml := Copy(NoteHtml, 1, Length(NoteHtml) - 4) + Rest + '</p>'
          else
            NoteHtml := NoteHtml + Rest;
          Notes := Notes + '<li id="fn-' + IntToStr(I + 1) + '">' + NoteHtml + '</li>' + #10;
        end;
      finally
        StampLines := True;
      end;
      Notes := Notes + '</ol></section>' + #10;
      Result := PlaceNoteRefs(Result + Notes, Order.Count);
    end;
  finally
    Order.Free;
    Texts.Free;
    Labels.Free;
    Lines.Free;
  end;
end;

{ A heading's text without its Markdown: no marks, and a link as its text. }
function PlainTitle(const S: string): string;
var
  I, J, N: Integer;
begin
  Result := '';
  N := Length(S);
  I := 1;
  while I <= N do
  begin
    if CharInSet(S[I], ['*', '`', '~']) then
      Inc(I)
    else if (S[I] = '_') and ((I = 1) or (I = N) or (S[I - 1] = ' ') or (S[I + 1] = ' ') or
      (S[I - 1] = '_') or (S[I + 1] = '_')) then
      Inc(I)
    else if S[I] = '[' then
    begin
      { [text](address) -> text }
      J := Pos('](', S, I);
      if J > 0 then
      begin
        Result := Result + PlainTitle(Copy(S, I + 1, J - I - 1));
        I := Pos(')', S, J);
        if I = 0 then
          I := N + 1
        else
          Inc(I);
      end
      else
      begin
        Result := Result + S[I];
        Inc(I);
      end;
    end
    else if (S[I] = '\') and (I < N) then
    begin
      Result := Result + S[I + 1];
      Inc(I, 2);
    end
    else
    begin
      Result := Result + S[I];
      Inc(I);
    end;
  end;
  Result := Trim(Result);
end;

function MarkdownOutline(const Markdown: string): TNysHeadings;
var
  Lines: TStringList;
  InCode: array of Boolean;
  I, P, Level, Count, Front: Integer;
  Line, Title: string;
begin
  Result := nil;
  Count := 0;
  Lines := TStringList.Create;
  try
    SplitLines(Markdown, Lines);
    SetLength(InCode, Lines.Count + 1);
    MarkFences(Lines, InCode);
    Front := FrontMatterLines(Lines);
    for I := Front to Lines.Count - 1 do
    begin
      if InCode[I] then
        Continue;
      Line := Lines[I];
      P := 1;
      while (P <= Length(Line)) and (P <= 3) and (Line[P] = ' ') do
        Inc(P);
      Level := 0;
      while (P <= Length(Line)) and (Line[P] = '#') do
      begin
        Inc(Level);
        Inc(P);
      end;
      if (Level < 1) or (Level > 6) then
        Continue;
      if (P <= Length(Line)) and not CharInSet(Line[P], [' ', #9]) then
        Continue;
      Title := Trim(Copy(Line, P, MaxInt));
      { closing marks: "## Title ##" }
      P := Length(Title);
      while (P >= 1) and (Title[P] = '#') do
        Dec(P);
      if (P < Length(Title)) and ((P = 0) or (Title[P] = ' ')) then
        Title := Trim(Copy(Title, 1, P));
      Title := PlainTitle(Title);
      if Title = '' then
        Continue;
      if Count = Length(Result) then
        SetLength(Result, Count * 2 + 16);
      Result[Count].Level := Level;
      Result[Count].Line := I + 1;
      Result[Count].Title := Title;
      Inc(Count);
    end;
  finally
    Lines.Free;
  end;
  SetLength(Result, Count);
end;

function PreviewCss: string;
begin
  Result :=
    ':root { color-scheme: light; --bg: #ffffff; --fg: #1b1b1b; --muted: #606060;' +
    '--accent: #0054d2; --rule: #d9d9d9; --code-bg: #eff1f4; }' +
    // The dark colors are for the screen. A PDF is always in the light ones.
    '@media screen { html[data-theme="dark"] { color-scheme: dark; --bg: #1e1e1e; --fg: #e8e8e8;' +
    '--muted: #a6a6a6; --accent: #6cb6ff; --rule: #404040; --code-bg: #2d2f33; } }' +
    '@media print { html { -webkit-print-color-adjust: exact; print-color-adjust: exact; }' +
    'article { max-width: none; padding: 0; } h1, h2, h3, h4, h5, h6 { break-after: avoid; }' +
    'pre { white-space: pre-wrap; word-break: break-word; }' +
    'pre, table, blockquote, img { break-inside: avoid; } }' +
    'html, body { margin: 0; background: var(--bg); color: var(--fg); }' +
    'body { font-family: "Segoe UI", sans-serif; font-size: 17px; line-height: 1.65; }' +
    'article { max-width: 68ch; margin: 0 auto; padding: 48px 28px 80px; }' +
    'h1, h2, h3, h4, h5, h6 { line-height: 1.25; font-weight: 640; letter-spacing: -0.02em; margin: 1.4em 0 0.45em; }' +
    'h1 { font-size: 1.85em; } h2 { font-size: 1.4em; } h3 { font-size: 1.15em; }' +
    'p { margin: 0.7em 0; } a { color: var(--accent); }' +
    'blockquote { margin: 1em 0; padding: 0 0 0 1em; border-left: 3px solid var(--accent); color: var(--muted); }' +
    'code { font-family: "Cascadia Mono", Consolas, monospace; font-size: 0.9em;' +
    ' background: var(--code-bg); padding: 0.1em 0.35em; border-radius: 4px; }' +
    'pre { background: var(--code-bg); padding: 14px 16px; overflow: auto; border-radius: 6px; }' +
    'pre code { background: none; padding: 0; }' +
    'hr { border: 0; border-top: 1px solid var(--rule); margin: 1.6em 0; }' +
    'img { max-width: 100%; }' +
    'table { border-collapse: collapse; width: 100%; margin: 1em 0; }' +
    'th, td { border: 1px solid var(--rule); padding: 6px 10px; text-align: left; vertical-align: top; }' +
    'ul, ol { padding-left: 1.4em; } li { margin: 0.2em 0; }' +
    'input[type="checkbox"] { margin-right: 0.45em; }' +
    { code colors }
    ':root { --c-c: #6e7781; --c-s: #0a3069; --c-n: #0550ae; --c-k: #cf222e; --c-t: #116329; --c-a: #953800;' +
    ' --note: #0969da; --tip: #1a7f37; --important: #8250df; --warning: #9a6700; --caution: #cf222e; }' +
    '@media screen { html[data-theme="dark"] { --c-c: #8b949e; --c-s: #a5d6ff; --c-n: #79c0ff; --c-k: #ff7b72; --c-t: #7ee787;' +
    ' --c-a: #ffa657; --note: #4493f8; --tip: #3fb950; --important: #ab7df8; --warning: #d29922; --caution: #f85149; } }' +
    'pre .c { color: var(--c-c); font-style: italic; } pre .s { color: var(--c-s); }' +
    'pre .n { color: var(--c-n); } pre .k { color: var(--c-k); }' +
    'pre .t { color: var(--c-t); } pre .a { color: var(--c-a); }' +
    'pre .di { background: rgba(46,160,67,0.22); } pre .dd { background: rgba(248,81,73,0.22); }' +
    { front matter }
    'pre.frontmatter { border: 1px solid var(--rule); background: none; font-size: 0.85em; padding: 10px 14px; margin: 0 0 1.6em; }' +
    { > [!NOTE] and its relatives }
    '.markdown-alert { margin: 1em 0; padding: 0.1em 1em; border-left: 3px solid var(--note); }' +
    '.markdown-alert-title { font-weight: 640; color: var(--note); margin-bottom: 0.2em; }' +
    '.markdown-alert-tip { border-color: var(--tip); } .markdown-alert-tip .markdown-alert-title { color: var(--tip); }' +
    '.markdown-alert-important { border-color: var(--important); } .markdown-alert-important .markdown-alert-title { color: var(--important); }' +
    '.markdown-alert-warning { border-color: var(--warning); } .markdown-alert-warning .markdown-alert-title { color: var(--warning); }' +
    '.markdown-alert-caution { border-color: var(--caution); } .markdown-alert-caution .markdown-alert-title { color: var(--caution); }' +
    { footnotes }
    'sup.fnref { font-size: 0.75em; line-height: 0; } sup.fnref a, a.fnback { text-decoration: none; }' +
    '.footnotes { margin-top: 2.4em; padding-top: 0.6em; border-top: 1px solid var(--rule); font-size: 0.9em; color: var(--muted); }' +
    '::selection { background: color-mix(in srgb, var(--accent) 35%, transparent); }';
end;

function PreviewScript: string;
begin
  Result :=
    'function nysScrollTo(line){' +
    'var nodes=document.querySelectorAll("[data-line]");' +
    'var best=null,bestLine=-1,i,n;' +
    'for(i=0;i<nodes.length;i++){' +
    'n=parseInt(nodes[i].getAttribute("data-line"),10);' +
    'if(n<=line&&n>=bestLine){best=nodes[i];bestLine=n;}}' +
    'if(best)best.scrollIntoView({block:"start"});}' +
    'function nysTopLine(){' +
    'var nodes=document.querySelectorAll("[data-line]");' +
    'var i,r;' +
    'for(i=0;i<nodes.length;i++){' +
    'r=nodes[i].getBoundingClientRect();' +
    'if(r.bottom>8)return parseInt(nodes[i].getAttribute("data-line"),10);}' +
    'return 1;}' +
    // <base> points at the document's folder, so a bare #anchor link would
    // leave the page. Scroll to the heading instead.
    'document.addEventListener("click",function(e){' +
    'var a=e.target.closest?e.target.closest("a"):null;if(!a)return;' +
    'var h=a.getAttribute("href");if(!h||h.charAt(0)!=="#")return;' +
    'e.preventDefault();var t=null;' +
    'try{t=document.getElementById(decodeURIComponent(h.slice(1)));}catch(x){}' +
    'if(t)t.scrollIntoView({block:"start"});});' +
    // Keeps the page level with the editor: line is the first line the
    // editor shows. Between two marked blocks the position is in proportion.
    'function nysSync(line,end){' +
    'var se=document.scrollingElement||document.documentElement;' +
    'if(end){se.scrollTop=se.scrollHeight;return;}' +
    'var ns=document.querySelectorAll("[data-line]");' +
    'var a=null,al=0,b=null,bl=0,i,n;' +
    'for(i=0;i<ns.length;i++){n=parseInt(ns[i].getAttribute("data-line"),10);' +
    'if(n<=line){if(n>=al){a=ns[i];al=n;}}else{b=ns[i];bl=n;break;}}' +
    'if(!a){se.scrollTop=0;return;}' +
    'var ta=a.getBoundingClientRect().top+se.scrollTop,y=ta;' +
    'if(b&&bl>al){var tb=b.getBoundingClientRect().top+se.scrollTop;y=ta+(tb-ta)*(line-al)/(bl-al);}' +
    'se.scrollTop=Math.max(0,y-12);}' +
    // The program sends the new body while the text is being edited, so the
    // page changes in place and keeps its position.
    'if(window.chrome&&window.chrome.webview){' +
    'window.chrome.webview.addEventListener("message",function(e){var d=e.data;' +
    'if(!d||typeof d.html!=="string")return;' +
    'var se=document.scrollingElement||document.documentElement,y=se.scrollTop;' +
    'document.querySelector("article").innerHTML=d.html;' +
    'if(d.line>0)nysSync(d.line,d.end);else se.scrollTop=y;});' +
    // Tells the program which line is at the top, a moment after a scroll.
    'var nysT=0;window.addEventListener("scroll",function(){clearTimeout(nysT);' +
    'nysT=setTimeout(function(){window.chrome.webview.postMessage("top:"+nysTopLine());},120);},' +
    '{passive:true});}';
end;

function BuildPreviewPage(const Fragment, PageTitle, BaseHref, ThemeName: string): string;
var
  Theme, Base, Title: string;
begin
  Theme := ThemeName;
  if (Theme <> 'dark') and (Theme <> 'light') then
    Theme := 'light';
  Title := HtmlEscape(PageTitle);
  Base := '';
  if BaseHref <> '' then
    Base := '<base href="' + HtmlEscape(BaseHref) + '">';
  Result :=
    '<!DOCTYPE html><html data-theme="' + Theme + '"><head><meta charset="utf-8">' +
    Base + '<title>' + Title + '</title><style>' + PreviewCss + '</style></head><body>' +
    '<article>' + Fragment + '</article><script>' + PreviewScript + '</script></body></html>';
end;

end.
