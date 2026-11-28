unit Nys.CodeColor;

{ Colors for the code blocks of the rendered page. No VCL and no LCL.

  This is not a parser. One small scanner knows what a comment, a string, a
  number and a word look like in a family of languages, and marks them. That
  is enough to make code readable, and it stays small: there is no script
  library in the page.

  The marks are <span class="x"> with these classes:
    c comment   s string   n number   k keyword
    t tag or section name   a attribute, key or variable
    di, dd  added and removed lines of a diff }

interface

{ Html is Code with the marks in it, ready to go inside <pre><code>.
  False when the language is not one of ours: Html is then not set, and the
  caller writes the code as plain text. }
function ColorCode(const Language, Code: string; out Html: string): Boolean;

implementation

uses
  System.SysUtils,
  System.Classes;

type
  TFamily = (fmGeneric, fmJson, fmCss, fmXml, fmKeyValue, fmDiff);

  TLang = record
    Family: TFamily;
    Line1, Line2: string;           { line comments }
    Open1, Close1: string;          { block comments }
    Open2, Close2: string;
    Quotes: string;                 { characters that start a string }
    Triple: Boolean;                { """ and ''' strings }
    Backslash: Boolean;             { \ escapes the next character in a string }
    AnyCase: Boolean;               { keywords in any letter case }
    Dollar: Boolean;                { $name is a variable }
    Words: string;                  { keywords, between spaces }
  end;

const
  WordsC = ' auto break case char const continue default do double else enum extern float for goto if' +
    ' inline int long register return short signed sizeof static struct switch typedef union unsigned' +
    ' void volatile while bool true false nullptr NULL class namespace template typename public private' +
    ' protected virtual override using new delete try catch throw this operator friend constexpr ';
  WordsCSharp = ' abstract as base bool break byte case catch char checked class const continue decimal' +
    ' default delegate do double else enum event explicit extern false finally fixed float for foreach' +
    ' goto if implicit in int interface internal is lock long namespace new null object operator out' +
    ' override params private protected public readonly ref return sbyte sealed short sizeof static' +
    ' string struct switch this throw true try typeof uint ulong unchecked unsafe ushort using var' +
    ' virtual void volatile while async await get set record yield ';
  WordsJava = ' abstract assert boolean break byte case catch char class const continue default do double' +
    ' else enum extends final finally float for goto if implements import instanceof int interface long' +
    ' native new null package private protected public return short static super switch synchronized' +
    ' this throw throws transient true false try var void volatile while record ';
  WordsJs = ' async await break case catch class const continue debugger default delete do else export' +
    ' extends false finally for from function get if import in instanceof let new null of return set' +
    ' static super switch this throw true try typeof undefined var void while with yield as interface' +
    ' type enum implements private protected public readonly declare namespace abstract any string' +
    ' number boolean never unknown ';
  WordsGo = ' break case chan const continue default defer else fallthrough for func go goto if import' +
    ' interface map package range return select struct switch type var true false nil string int' +
    ' int64 int32 uint byte rune bool error float64 ';
  WordsRust = ' as async await break const continue crate dyn else enum extern false fn for if impl in' +
    ' let loop match mod move mut pub ref return self Self static struct super trait true type unsafe' +
    ' use where while ';
  WordsSwift = ' as associatedtype break case catch class continue default defer deinit do else enum' +
    ' extension fallthrough false fileprivate final for func guard if import in init inout internal is' +
    ' let nil open operator override private protocol public repeat return self static struct' +
    ' subscript super switch throw throws true try typealias var where while fun val when object' +
    ' companion data sealed suspend null package ';
  WordsPhp = ' abstract and array as break callable case catch class clone const continue declare' +
    ' default do echo else elseif empty endif endforeach endwhile extends final finally fn for foreach' +
    ' function global if implements include instanceof interface isset list namespace new null or' +
    ' print private protected public require return static switch throw trait true false try unset' +
    ' use var while yield ';
  WordsPascal = ' and array as asm begin case class const constructor destructor dispinterface div do' +
    ' downto else end except exports file finalization finally for function goto if implementation in' +
    ' inherited initialization inline interface is label library mod nil not object of or packed' +
    ' procedure program property raise record repeat resourcestring set shl shr string then' +
    ' threadvar to try type unit until uses var while with xor private protected public published' +
    ' strict override virtual abstract overload reintroduce out read write default true false' +
    ' result self exit break continue ';
  WordsPython = ' False None True and as assert async await break class continue def del elif else' +
    ' except finally for from global if import in is lambda nonlocal not or pass raise return try' +
    ' while with yield self print ';
  WordsRuby = ' alias and begin break case class def defined do else elsif end ensure false for if in' +
    ' module next nil not or redo rescue retry return self super then true undef unless until when' +
    ' while yield require puts attr_accessor attr_reader ';
  WordsLua = ' and break do else elseif end false for function goto if in local nil not or repeat' +
    ' return then true until while ';
  WordsShell = ' if then else elif fi for while until do done case esac in function select time' +
    ' return exit export local readonly declare unset set echo cd source alias sudo ';
  WordsPowerShell = ' begin break catch class continue data do dynamicparam else elseif end enum exit' +
    ' filter finally for foreach from function if in param process return switch throw trap try' +
    ' until using while ';
  WordsBatch = ' call cd cls copy del dir do echo else endlocal errorlevel exist exit for goto if in' +
    ' md mkdir move not off on pause popd pushd rd rem ren set setlocal shift start ';
  WordsSql = ' add all alter and as asc begin between by case check column commit constraint create' +
    ' cross database default delete desc distinct drop else end exists foreign from full group having' +
    ' if in index inner insert into is join key left like limit not null on or order outer primary' +
    ' references right rollback select set table then top union unique update values view when where' +
    ' with int integer varchar char text date datetime timestamp boolean decimal numeric ';
  WordsJson = ' true false null ';
  WordsKeyValue = ' true false yes no on off null ';

function Esc(const S: string): string;
var
  I: Integer;
  B: TStringBuilder;
begin
  B := TStringBuilder.Create(Length(S) + 16);
  try
    for I := 1 to Length(S) do
      case S[I] of
        '&': B.Append('&amp;');
        '<': B.Append('&lt;');
        '>': B.Append('&gt;');
        '"': B.Append('&quot;');
      else
        B.Append(S[I]);
      end;
    Result := B.ToString;
  finally
    B.Free;
  end;
end;

function Mark(const Cls, S: string): string;
begin
  if S = '' then
    Result := ''
  else if Cls = '' then
    Result := Esc(S)
  else
    Result := '<span class="' + Cls + '">' + Esc(S) + '</span>';
end;

function Generic(const Line1, Line2, Open1, Close1, Quotes, Words: string): TLang;
begin
  Result.Family := fmGeneric;
  Result.Line1 := Line1;
  Result.Line2 := Line2;
  Result.Open1 := Open1;
  Result.Close1 := Close1;
  Result.Open2 := '';
  Result.Close2 := '';
  Result.Quotes := Quotes;
  Result.Triple := False;
  Result.Backslash := True;
  Result.AnyCase := False;
  Result.Dollar := False;
  Result.Words := Words;
end;

function FindLang(const Name: string; out L: TLang): Boolean;
var
  N: string;
begin
  Result := True;
  N := LowerCase(Name);
  if (N = 'c') or (N = 'cpp') or (N = 'c++') or (N = 'h') or (N = 'hpp') or (N = 'cc') or
     (N = 'objc') or (N = 'arduino') then
    L := Generic('//', '', '/*', '*/', '"''', WordsC)
  else if (N = 'cs') or (N = 'csharp') or (N = 'c#') then
    L := Generic('//', '', '/*', '*/', '"''', WordsCSharp)
  else if (N = 'java') or (N = 'scala') or (N = 'groovy') or (N = 'dart') then
    L := Generic('//', '', '/*', '*/', '"''', WordsJava)
  else if (N = 'js') or (N = 'javascript') or (N = 'ts') or (N = 'typescript') or (N = 'jsx') or
          (N = 'tsx') or (N = 'mjs') then
    L := Generic('//', '', '/*', '*/', '"''`', WordsJs)
  else if (N = 'go') or (N = 'golang') then
    L := Generic('//', '', '/*', '*/', '"''`', WordsGo)
  else if (N = 'rust') or (N = 'rs') then
    L := Generic('//', '', '/*', '*/', '"', WordsRust)
  else if (N = 'swift') or (N = 'kotlin') or (N = 'kt') then
    L := Generic('//', '', '/*', '*/', '"', WordsSwift)
  else if N = 'php' then
  begin
    L := Generic('//', '#', '/*', '*/', '"''', WordsPhp);
    L.Dollar := True;
  end
  else if (N = 'pascal') or (N = 'delphi') or (N = 'pas') or (N = 'objectpascal') or
          (N = 'freepascal') or (N = 'fpc') or (N = 'lazarus') or (N = 'dpr') then
  begin
    L := Generic('//', '', '{', '}', '''', WordsPascal);
    L.Open2 := '(*';
    L.Close2 := '*)';
    L.Backslash := False;
    L.AnyCase := True;
  end
  else if (N = 'python') or (N = 'py') or (N = 'python3') then
  begin
    L := Generic('#', '', '', '', '"''', WordsPython);
    L.Triple := True;
  end
  else if (N = 'ruby') or (N = 'rb') then
    L := Generic('#', '', '', '', '"''', WordsRuby)
  else if N = 'lua' then
    L := Generic('--', '', '--[[', ']]', '"''', WordsLua)
  else if (N = 'sh') or (N = 'bash') or (N = 'zsh') or (N = 'shell') or (N = 'console') or
          (N = 'shellscript') then
  begin
    L := Generic('#', '', '', '', '"''', WordsShell);
    L.Dollar := True;
  end
  else if (N = 'powershell') or (N = 'ps1') or (N = 'pwsh') or (N = 'ps') then
  begin
    L := Generic('#', '', '<#', '#>', '"''', WordsPowerShell);
    L.Backslash := False;
    L.AnyCase := True;
    L.Dollar := True;
  end
  else if (N = 'bat') or (N = 'cmd') or (N = 'batch') or (N = 'dos') then
  begin
    L := Generic('::', 'rem ', '', '', '"', WordsBatch);
    L.Backslash := False;
    L.AnyCase := True;
  end
  else if (N = 'sql') or (N = 'mysql') or (N = 'pgsql') or (N = 'postgresql') or (N = 'tsql') or
          (N = 'sqlite') or (N = 'plsql') then
  begin
    L := Generic('--', '', '/*', '*/', '''"', WordsSql);
    L.Backslash := False;
    L.AnyCase := True;
  end
  else if (N = 'json') or (N = 'jsonc') or (N = 'json5') then
  begin
    L := Generic('//', '', '/*', '*/', '"', WordsJson);
    L.Family := fmJson;
  end
  else if (N = 'css') or (N = 'scss') or (N = 'less') then
  begin
    L := Generic('', '', '/*', '*/', '"''', '');
    if N <> 'css' then
      L.Line1 := '//';
    L.Family := fmCss;
  end
  else if (N = 'xml') or (N = 'html') or (N = 'htm') or (N = 'xhtml') or (N = 'svg') or
          (N = 'xaml') or (N = 'dproj') or (N = 'csproj') or (N = 'vue') then
  begin
    L := Generic('', '', '<!--', '-->', '"''', '');
    L.Family := fmXml;
  end
  else if (N = 'yaml') or (N = 'yml') or (N = 'toml') or (N = 'ini') or (N = 'properties') or
          (N = 'conf') or (N = 'cfg') or (N = 'env') or (N = 'dotenv') then
  begin
    L := Generic('#', '', '', '', '"''', WordsKeyValue);
    if (N = 'ini') or (N = 'properties') or (N = 'conf') or (N = 'cfg') then
      L.Line2 := ';';
    L.Family := fmKeyValue;
    L.AnyCase := True;
  end
  else if (N = 'diff') or (N = 'patch') then
  begin
    L := Generic('', '', '', '', '', '');
    L.Family := fmDiff;
  end
  else
    Result := False;
end;

function IsWordStart(C: Char): Boolean;
begin
  Result := CharInSet(C, ['A'..'Z', 'a'..'z', '_']) or (C > #127);
end;

function IsWordChar(C: Char): Boolean;
begin
  Result := IsWordStart(C) or CharInSet(C, ['0'..'9']);
end;

function StartsAt(const S, Sub: string; At: Integer; AnyCase: Boolean): Boolean;
var
  I: Integer;
begin
  Result := False;
  if (Sub = '') or (At + Length(Sub) - 1 > Length(S)) then
    Exit;
  for I := 1 to Length(Sub) do
    if AnyCase then
    begin
      if UpCase(S[At + I - 1]) <> UpCase(Sub[I]) then
        Exit;
    end
    else if S[At + I - 1] <> Sub[I] then
      Exit;
  Result := True;
end;

{ Position of the end of line at or after At: the index of the first line
  break character, or Length + 1. }
function LineEnd(const S: string; At: Integer): Integer;
begin
  Result := At;
  while (Result <= Length(S)) and not CharInSet(S[Result], [#10, #13]) do
    Inc(Result);
end;

{ The scanner for most languages. JSON and CSS use it too, with one extra
  rule each for what comes before a colon. }
function ScanGeneric(const L: TLang; const S: string): string;
var
  B: TStringBuilder;
  I, J, N, K: Integer;
  C, Q: Char;
  W, Cls: string;
  Done: Boolean;

  function BlockComment(const Open, Close: string): Boolean;
  var
    E: Integer;
  begin
    Result := StartsAt(S, Open, I, False);
    if not Result then
      Exit;
    E := Pos(Close, S, I + Length(Open));
    if E = 0 then
      E := N + 1
    else
      E := E + Length(Close);
    B.Append(Mark('c', Copy(S, I, E - I)));
    I := E;
  end;

  function LineComment(const Start: string): Boolean;
  var
    E: Integer;
  begin
    Result := StartsAt(S, Start, I, L.AnyCase);
    if not Result then
      Exit;
    { "rem " and the like only at the start of a line }
    if IsWordStart(Start[1]) then
    begin
      E := I - 1;
      while (E >= 1) and CharInSet(S[E], [' ', #9, '@']) do
        Dec(E);
      if (E >= 1) and not CharInSet(S[E], [#10, #13]) then
      begin
        Result := False;
        Exit;
      end;
    end;
    E := LineEnd(S, I);
    B.Append(Mark('c', Copy(S, I, E - I)));
    I := E;
  end;

begin
  N := Length(S);
  B := TStringBuilder.Create(N * 2);
  try
    I := 1;
    while I <= N do
    begin
      C := S[I];
      if BlockComment(L.Open1, L.Close1) or BlockComment(L.Open2, L.Close2) or
         LineComment(L.Line1) or LineComment(L.Line2) then
        Continue;
      if Pos(C, L.Quotes) > 0 then
      begin
        Q := C;
        J := I + 1;
        if L.Triple and (J + 1 <= N) and (S[J] = Q) and (S[J + 1] = Q) then
        begin
          K := Pos(StringOfChar(Q, 3), S, I + 3);
          if K = 0 then
            J := N + 1
          else
            J := K + 3;
        end
        else
        begin
          Done := False;
          while (J <= N) and not Done do
          begin
            if L.Backslash and (S[J] = '\') and (J < N) then
              Inc(J, 2)
            else if S[J] = Q then
            begin
              Inc(J);
              Done := True;
            end
            else if CharInSet(S[J], [#10, #13]) and (Q <> '`') then
              Done := True
            else
              Inc(J);
          end;
          if J > N + 1 then
            J := N + 1;
        end;
        Cls := 's';
        { a JSON string before a colon is a key }
        if L.Family = fmJson then
        begin
          K := J;
          while (K <= N) and CharInSet(S[K], [' ', #9]) do
            Inc(K);
          if (K <= N) and (S[K] = ':') then
            Cls := 'a';
        end;
        B.Append(Mark(Cls, Copy(S, I, J - I)));
        I := J;
        Continue;
      end;
      if L.Dollar and (C = '$') and (I < N) and (IsWordStart(S[I + 1]) or (S[I + 1] = '{')) then
      begin
        J := I + 1;
        if S[J] = '{' then
        begin
          while (J <= N) and (S[J] <> '}') and not CharInSet(S[J], [#10, #13]) do
            Inc(J);
          if (J <= N) and (S[J] = '}') then
            Inc(J);
        end
        else
          while (J <= N) and IsWordChar(S[J]) do
            Inc(J);
        B.Append(Mark('a', Copy(S, I, J - I)));
        I := J;
        Continue;
      end;
      if CharInSet(C, ['0'..'9']) and ((I = 1) or not IsWordChar(S[I - 1])) then
      begin
        J := I + 1;
        while (J <= N) and (IsWordChar(S[J]) or
          ((S[J] = '.') and (J < N) and CharInSet(S[J + 1], ['0'..'9']))) do
          Inc(J);
        B.Append(Mark('n', Copy(S, I, J - I)));
        I := J;
        Continue;
      end;
      if IsWordStart(C) or ((L.Family = fmCss) and CharInSet(C, ['@', '-'])) then
      begin
        J := I + 1;
        while (J <= N) and (IsWordChar(S[J]) or ((L.Family = fmCss) and (S[J] = '-'))) do
          Inc(J);
        W := Copy(S, I, J - I);
        Cls := '';
        if L.Family = fmCss then
        begin
          { @media and the like, and the name of a property }
          if C = '@' then
            Cls := 'k'
          else
          begin
            K := J;
            while (K <= N) and CharInSet(S[K], [' ', #9]) do
              Inc(K);
            if (K <= N) and (S[K] = ':') and (K < N) and (S[K + 1] <> ':') then
              Cls := 'a';
          end;
        end
        else if L.AnyCase then
        begin
          if Pos(' ' + LowerCase(W) + ' ', L.Words) > 0 then
            Cls := 'k';
        end
        else if Pos(' ' + W + ' ', L.Words) > 0 then
          Cls := 'k';
        B.Append(Mark(Cls, W));
        I := J;
        Continue;
      end;
      { anything else, up to the next character that could start something }
      J := I + 1;
      while (J <= N) and not IsWordChar(S[J]) and (Pos(S[J], L.Quotes) = 0) and
        not CharInSet(S[J], ['/', '#', '-', '{', '(', '<', ':', ';', '$', '@', #10, #13]) do
        Inc(J);
      B.Append(Esc(Copy(S, I, J - I)));
      I := J;
    end;
    Result := B.ToString;
  finally
    B.Free;
  end;
end;

{ XML and HTML: comments, tag names, attribute names and their values. }
function ScanXml(const S: string): string;
var
  B: TStringBuilder;
  I, J, N: Integer;
  Q: Char;
begin
  N := Length(S);
  B := TStringBuilder.Create(N * 2);
  try
    I := 1;
    while I <= N do
    begin
      if StartsAt(S, '<!--', I, False) then
      begin
        J := Pos('-->', S, I + 4);
        if J = 0 then
          J := N + 1
        else
          J := J + 3;
        B.Append(Mark('c', Copy(S, I, J - I)));
        I := J;
      end
      else if S[I] = '<' then
      begin
        { "<", "</", "<?" or "<!", then the name }
        J := I + 1;
        if (J <= N) and CharInSet(S[J], ['/', '?', '!']) then
          Inc(J);
        B.Append(Esc(Copy(S, I, J - I)));
        I := J;
        while (J <= N) and (IsWordChar(S[J]) or CharInSet(S[J], [':', '-', '.'])) do
          Inc(J);
        B.Append(Mark('t', Copy(S, I, J - I)));
        I := J;
        { inside the tag }
        while (I <= N) and (S[I] <> '>') do
        begin
          if CharInSet(S[I], ['"', '''']) then
          begin
            Q := S[I];
            J := I + 1;
            while (J <= N) and (S[J] <> Q) do
              Inc(J);
            if J <= N then
              Inc(J);
            B.Append(Mark('s', Copy(S, I, J - I)));
            I := J;
          end
          else if IsWordStart(S[I]) then
          begin
            J := I + 1;
            while (J <= N) and (IsWordChar(S[J]) or CharInSet(S[J], [':', '-', '.'])) do
              Inc(J);
            B.Append(Mark('a', Copy(S, I, J - I)));
            I := J;
          end
          else
          begin
            B.Append(Esc(S[I]));
            Inc(I);
          end;
        end;
      end
      else
      begin
        J := I + 1;
        while (J <= N) and (S[J] <> '<') do
          Inc(J);
        B.Append(Esc(Copy(S, I, J - I)));
        I := J;
      end;
    end;
    Result := B.ToString;
  finally
    B.Free;
  end;
end;

{ YAML, TOML, INI and .env: a line is a comment, a [section], or a key with
  a value. The value goes through the general scanner. }
function ScanKeyValue(const L: TLang; const S: string): string;
var
  B: TStringBuilder;
  Lines: TStringList;
  I, P, K, Sep: Integer;
  Line, Lead, T: string;
  Value: TLang;
begin
  Value := L;
  Value.Family := fmGeneric;
  B := TStringBuilder.Create(Length(S) * 2);
  Lines := TStringList.Create;
  try
    Lines.LineBreak := #10;
    Lines.Text := StringReplace(S, #13, '', [rfReplaceAll]);
    for I := 0 to Lines.Count - 1 do
    begin
      Line := Lines[I];
      P := 1;
      while (P <= Length(Line)) and CharInSet(Line[P], [' ', #9]) do
        Inc(P);
      Lead := Copy(Line, 1, P - 1);
      T := Copy(Line, P, MaxInt);
      if T = '' then
        B.Append(Lead)
      else if StartsAt(T, L.Line1, 1, False) or StartsAt(T, L.Line2, 1, False) then
        B.Append(Lead).Append(Mark('c', T))
      else if (T[1] = '[') and (T[Length(T)] = ']') and (Pos('=', T) = 0) and (Pos(',', T) = 0) then
        B.Append(Lead).Append(Mark('t', T))
      else
      begin
        { a list item's dash stays plain }
        K := 1;
        while (K <= Length(T)) and CharInSet(T[K], ['-', ' ']) and
          ((T[K] = ' ') or ((K < Length(T)) and (T[K + 1] = ' '))) do
          Inc(K);
        Sep := K;
        while (Sep <= Length(T)) and not CharInSet(T[Sep], [':', '=', '"', '''', '#']) do
          Inc(Sep);
        if (Sep <= Length(T)) and CharInSet(T[Sep], [':', '=']) and (Sep > K) and
           ((T[Sep] = '=') or (Sep = Length(T)) or (T[Sep + 1] = ' ')) then
          B.Append(Lead).Append(Esc(Copy(T, 1, K - 1))).Append(Mark('a', Copy(T, K, Sep - K)))
            .Append(Esc(T[Sep])).Append(ScanGeneric(Value, Copy(T, Sep + 1, MaxInt)))
        else
          B.Append(Lead).Append(Esc(Copy(T, 1, K - 1))).Append(ScanGeneric(Value, Copy(T, K, MaxInt)));
      end;
      if I < Lines.Count - 1 then
        B.Append(#10);
    end;
    if (S <> '') and CharInSet(S[Length(S)], [#10, #13]) then
      B.Append(#10);
    Result := B.ToString;
  finally
    Lines.Free;
    B.Free;
  end;
end;

function ScanDiff(const S: string): string;
var
  B: TStringBuilder;
  Lines: TStringList;
  I: Integer;
  Line, Cls: string;
begin
  B := TStringBuilder.Create(Length(S) * 2);
  Lines := TStringList.Create;
  try
    Lines.LineBreak := #10;
    Lines.Text := StringReplace(S, #13, '', [rfReplaceAll]);
    for I := 0 to Lines.Count - 1 do
    begin
      Line := Lines[I];
      Cls := '';
      if Line.StartsWith('+++') or Line.StartsWith('---') or Line.StartsWith('diff ') or
         Line.StartsWith('index ') then
        Cls := 'c'
      else if Line.StartsWith('@@') then
        Cls := 'k'
      else if Line.StartsWith('+') then
        Cls := 'di'
      else if Line.StartsWith('-') then
        Cls := 'dd';
      B.Append(Mark(Cls, Line));
      if I < Lines.Count - 1 then
        B.Append(#10);
    end;
    if (S <> '') and CharInSet(S[Length(S)], [#10, #13]) then
      B.Append(#10);
    Result := B.ToString;
  finally
    Lines.Free;
    B.Free;
  end;
end;

function ColorCode(const Language, Code: string; out Html: string): Boolean;
var
  L: TLang;
begin
  Result := FindLang(Language, L);
  if not Result then
    Exit;
  case L.Family of
    fmXml: Html := ScanXml(Code);
    fmKeyValue: Html := ScanKeyValue(L, Code);
    fmDiff: Html := ScanDiff(Code);
  else
    Html := ScanGeneric(L, Code);
  end;
end;

end.
