unit Nys.EditCommands;

{ String edits for the format bar. The shell applies the result with SelText.
  No VCL and no LCL. }

interface

type
  TNysLines = array of string;

{ Puts a block mark (heading, quote, list, task) on whole lines, or takes it
  off again. See the comment at the implementation. }
procedure ApplyLinePrefix(var Lines: TNysLines; const Prefix: string);

{ Bold, italic, strikethrough, inline code: puts Mark around the selection,
  or takes it off when it is already there. See the implementation. }
function ToggleInline(const Selected, Before, After, Mark: string;
  out TakeBefore, TakeAfter, SelFrom, SelLen: Integer): string;

{ A block (code fence, table, rule) goes on lines of its own, with a blank
  line between it and the text around it. See the implementation. }
function BlockInsert(const Body, Before, After: string; PrevBlank, NextBlank: Boolean;
  out LeadBreaks: Integer): string;

function FenceBlock(const Selected: string): string;
function LinkText(const Selected: string; Image: Boolean): string;
function TableSkeleton: string;
function RuleText: string;

implementation

uses
  System.SysUtils;

type
  TMarkKind = (mkNone, mkHeading, mkQuote, mkBullet, mkTask, mkNumber);

function IndentLength(const Line: string): Integer;
begin
  Result := 0;
  while (Result < Length(Line)) and ((Line[Result + 1] = ' ') or (Line[Result + 1] = #9)) do
    Inc(Result);
end;

function PrefixKind(const Prefix: string): TMarkKind;
begin
  if Prefix = '' then
    Result := mkNone
  else if Prefix[1] = '#' then
    Result := mkHeading
  else if Prefix[1] = '>' then
    Result := mkQuote
  else if Prefix = '- [ ] ' then
    Result := mkTask
  else if CharInSet(Prefix[1], ['0'..'9']) then
    Result := mkNumber
  else
    Result := mkBullet;
end;

{ Length of the list mark at the start of Rest, and which kind it is.
  Bullets are "- ", "* " and "+ ". Numbers end in "." or ")". }
function ListMark(const Rest: string; out Kind: TMarkKind): Integer;
var
  N: Integer;
  Box: string;
begin
  Result := 0;
  Kind := mkNone;
  if Length(Rest) < 2 then
    Exit;
  if CharInSet(Rest[1], ['-', '*', '+']) and (Rest[2] = ' ') then
  begin
    Box := Copy(Rest, 3, 4);
    if (Box = '[ ] ') or (Box = '[x] ') or (Box = '[X] ') then
    begin
      Kind := mkTask;
      Result := 6;
    end
    else
    begin
      Kind := mkBullet;
      Result := 2;
    end;
    Exit;
  end;
  N := 0;
  while (N < Length(Rest)) and CharInSet(Rest[N + 1], ['0'..'9']) do
    Inc(N);
  if (N > 0) and (N <= 9) and (N + 2 <= Length(Rest)) and
     CharInSet(Rest[N + 1], ['.', ')']) and (Rest[N + 2] = ' ') then
  begin
    Kind := mkNumber;
    Result := N + 2;
  end;
end;

{ Length of the mark of the same family already at the start of Rest, or 0.
  Bullets, tasks and numbers are one family: each replaces the others.
  Same is true when the line already has the kind of mark Prefix would add. }
function ExistingMark(const Rest, Prefix: string; out Same: Boolean): Integer;
var
  N: Integer;
  Kind: TMarkKind;
begin
  Result := 0;
  Same := False;
  if Rest = '' then
    Exit;
  case PrefixKind(Prefix) of
    mkHeading:
      begin
        N := 0;
        while (N < Length(Rest)) and (Rest[N + 1] = '#') do
          Inc(N);
        if (N = 0) or (N > 6) then
          Exit;
        if N < Length(Rest) then
        begin
          if Rest[N + 1] <> ' ' then
            Exit;
          Result := N + 1;
        end
        else
          Result := N;
        Same := N = Length(Trim(Prefix));
      end;
    mkQuote:
      if Rest[1] = '>' then
      begin
        Result := 1;
        if (Length(Rest) > 1) and (Rest[2] = ' ') then
          Result := 2;
        Same := True;
      end;
    mkBullet, mkTask, mkNumber:
      begin
        Result := ListMark(Rest, Kind);
        Same := Kind = PrefixKind(Prefix);
      end;
  end;
end;

{ The mark always goes at the start of the line, after any indent, wherever
  the caret or the selection was.

  If every line already has this mark, it is taken off: the button toggles.
  Otherwise each line gets it, replacing a mark of the same family, so
  Heading 2 on a Heading 1 line gives "## " and not "## # ". Numbered lines
  count up from 1. Blank lines inside a block of several lines are left
  blank. }
procedure ApplyLinePrefix(var Lines: TNysLines; const Prefix: string);
var
  I, Ind, Len, Number: Integer;
  Same, AllSame, Skip, AnyText, Numbered: Boolean;
  Rest, Mark: string;
begin
  if (Length(Lines) = 0) or (Prefix = '') then
    Exit;
  Numbered := PrefixKind(Prefix) = mkNumber;
  AnyText := False;
  for I := 0 to High(Lines) do
    if Trim(Lines[I]) <> '' then
      AnyText := True;
  AllSame := True;
  for I := 0 to High(Lines) do
  begin
    if AnyText and (Trim(Lines[I]) = '') then
      Continue;
    Ind := IndentLength(Lines[I]);
    ExistingMark(Copy(Lines[I], Ind + 1, MaxInt), Prefix, Same);
    if not Same then
      AllSame := False;
  end;
  Number := 0;
  for I := 0 to High(Lines) do
  begin
    Skip := AnyText and (Trim(Lines[I]) = '');
    if Skip then
      Continue;
    Ind := IndentLength(Lines[I]);
    Rest := Copy(Lines[I], Ind + 1, MaxInt);
    Len := ExistingMark(Rest, Prefix, Same);
    { a line that already has the mark keeps it as written, so a ticked
      task stays ticked; numbers are still counted again }
    if Same and (not AllSame) and (not Numbered) then
      Continue;
    Delete(Rest, 1, Len);
    if AllSame then
      Mark := ''
    else if Numbered then
    begin
      Inc(Number);
      Mark := IntToStr(Number) + '. ';
    end
    else
      Mark := Prefix;
    Lines[I] := Copy(Lines[I], 1, Ind) + Mark + Rest;
  end;
end;

{ How many times C is repeated at the start, or at the end, of S. }
function MarkRun(const S: string; C: Char; AtEnd: Boolean): Integer;
begin
  Result := 0;
  if AtEnd then
    while (Result < Length(S)) and (S[Length(S) - Result] = C) do
      Inc(Result)
  else
    while (Result < Length(S)) and (S[Result + 1] = C) do
      Inc(Result);
end;

{ Does a run of this many mark characters include Mark? One star is italic,
  two are bold, three are both: so italic is there when the count is odd. }
function RunHasMark(Run: Integer; const Mark: string): Boolean;
begin
  if Mark = '*' then
    Result := Odd(Run)
  else
    Result := Run >= Length(Mark);
end;

{ Selected is the selection, Before and After the rest of its line on each
  side. The result replaces the selection together with TakeBefore characters
  in front of it and TakeAfter characters behind it. SelFrom and SelLen say
  which part of the result to leave selected.

  The mark is taken off when it is already there, either just outside the
  selection ("**|word|**") or as its first and last characters
  ("|**word**|"). Otherwise it is put on. Spaces at the ends of the selection
  stay outside the marks, because "** word **" is not bold. }
function ToggleInline(const Selected, Before, After, Mark: string;
  out TakeBefore, TakeAfter, SelFrom, SelLen: Integer): string;
var
  L, N, Lead, Trail, RunStart, RunEnd: Integer;
  C: Char;
  Core: string;
begin
  TakeBefore := 0;
  TakeAfter := 0;
  SelFrom := 0;
  L := Length(Mark);
  N := Length(Selected);
  if L = 0 then
  begin
    Result := Selected;
    SelLen := N;
    Exit;
  end;
  C := Mark[1];
  if RunHasMark(MarkRun(Before, C, True), Mark) and RunHasMark(MarkRun(After, C, False), Mark) then
  begin
    TakeBefore := L;
    TakeAfter := L;
    Result := Selected;
    SelLen := N;
    Exit;
  end;
  if N >= 2 * L then
  begin
    RunStart := MarkRun(Selected, C, False);
    RunEnd := MarkRun(Selected, C, True);
    if ((RunStart < N) and RunHasMark(RunStart, Mark) and RunHasMark(RunEnd, Mark)) or
       (Selected = Mark + Mark) then
    begin
      Result := Copy(Selected, L + 1, N - 2 * L);
      SelLen := Length(Result);
      Exit;
    end;
  end;
  Lead := 0;
  while (Lead < N) and (Selected[Lead + 1] = ' ') do
    Inc(Lead);
  Trail := 0;
  while (Trail < N - Lead) and (Selected[N - Trail] = ' ') do
    Inc(Trail);
  if Lead = N then
  begin
    { nothing but spaces, or nothing at all: an empty pair to type into }
    Lead := 0;
    Trail := 0;
  end;
  Core := Copy(Selected, Lead + 1, N - Lead - Trail);
  Result := Copy(Selected, 1, Lead) + Mark + Core + Mark + Copy(Selected, N - Trail + 1, Trail);
  SelFrom := Lead + L;
  SelLen := Length(Core);
end;

{ Body replaces the selection. Before is the text in front of the selection
  on its line, After the text behind it. PrevBlank and NextBlank say whether
  the lines above and below are blank, or missing.

  Text in front of the block ends its line there and a blank line follows;
  the same after it. Without the blank line a rule under a line of text
  would turn that line into a heading. LeadBreaks is the number of line
  breaks put in front of Body. }
function BlockInsert(const Body, Before, After: string; PrevBlank, NextBlank: Boolean;
  out LeadBreaks: Integer): string;
var
  I, TrailBreaks: Integer;
begin
  if Trim(Before) <> '' then
    LeadBreaks := 2
  else if not PrevBlank then
    LeadBreaks := 1
  else
    LeadBreaks := 0;
  if Trim(After) <> '' then
    TrailBreaks := 2
  else if not NextBlank then
    TrailBreaks := 1
  else
    TrailBreaks := 0;
  Result := '';
  for I := 1 to LeadBreaks do
    Result := Result + sLineBreak;
  Result := Result + Body;
  for I := 1 to TrailBreaks do
    Result := Result + sLineBreak;
end;

function FenceBlock(const Selected: string): string;
var
  Body: string;
begin
  Body := Selected;
  { whole lines were selected: the last line break is not part of the code }
  while (Body <> '') and CharInSet(Body[Length(Body)], [#13, #10]) do
    Delete(Body, Length(Body), 1);
  if Body = '' then
    Body := 'code';
  Result := '```' + sLineBreak + Body + sLineBreak + '```';
end;

function LinkText(const Selected: string; Image: Boolean): string;
var
  LabelText: string;
begin
  LabelText := Selected;
  if LabelText = '' then
  begin
    if Image then
      LabelText := 'image'
    else
      LabelText := 'text';
  end;
  Result := '[';
  if Image then
    Result := '!' + Result;
  Result := Result + LabelText + '](https://)';
end;

function TableSkeleton: string;
begin
  Result :=
    '| Column | Column |' + sLineBreak +
    '| --- | --- |' + sLineBreak +
    '|  |  |';
end;

function RuleText: string;
begin
  Result := '---';
end;

end.
