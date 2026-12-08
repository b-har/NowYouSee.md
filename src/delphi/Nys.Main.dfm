object MainForm: TMainForm
  Left = 0
  Top = 0
  Caption = 'NowYouSee.md'
  ClientHeight = 800
  ClientWidth = 1100
  Color = clBtnFace
  Constraints.MinHeight = 360
  Constraints.MinWidth = 936
  DoubleBuffered = True
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  Padding.Left = 8
  Padding.Top = 8
  Padding.Right = 8
  Padding.Bottom = 8
  Position = poScreenCenter
  ShowHint = True
  OnCloseQuery = FormCloseQuery
  OnCreate = FormCreate
  OnDestroy = FormDestroy
  OnResize = FormResize
  TextHeight = 15
  object Bar: TPanel
    Left = 8
    Top = 8
    Width = 1084
    Height = 32
    Align = alTop
    BevelOuter = bvNone
    DoubleBuffered = True
    ParentBackground = False
    ParentDoubleBuffered = False
    TabOrder = 0
    DesignSize = (
      1084
      32)
    object BtnView: TSpeedButton
      Left = 0
      Top = 0
      Width = 88
      Height = 24
      Hint = 'Show the rendered page (Ctrl+E switches)'
      GroupIndex = 1
      Down = True
      Caption = 'View'
      OnClick = ViewClick
    end
    object BtnEdit: TSpeedButton
      Left = 96
      Top = 0
      Width = 88
      Height = 24
      Hint = 'Edit the Markdown source (Ctrl+E switches)'
      GroupIndex = 1
      Caption = 'Edit'
      OnClick = EditClick
    end
    object BtnSplit: TSpeedButton
      Left = 192
      Top = 0
      Width = 88
      Height = 24
      Hint = 'Edit on the left, the page on the right (Ctrl+Shift+E)'
      GroupIndex = 1
      Caption = 'Split'
      OnClick = SplitClick
    end
    object BtnBack: TSpeedButton
      Left = 296
      Top = 0
      Width = 32
      Height = 24
      Hint = 'Back to the file before this one (Alt+Left)'
      Caption = '<'
      OnClick = BackClick
    end
    object BtnForward: TSpeedButton
      Left = 336
      Top = 0
      Width = 32
      Height = 24
      Hint = 'Forward again (Alt+Right)'
      Caption = '>'
      OnClick = ForwardClick
    end
    object BtnNew: TSpeedButton
      Left = 384
      Top = 0
      Width = 32
      Height = 24
      Hint = 'New, empty document (Ctrl+N)'
      Caption = 'New'
      OnClick = NewClick
    end
    object BtnOpen: TSpeedButton
      Left = 424
      Top = 0
      Width = 32
      Height = 24
      Hint = 'Open a Markdown file (Ctrl+O)'
      Caption = 'Open'
      OnClick = OpenClick
    end
    object BtnRecent: TSpeedButton
      Left = 464
      Top = 0
      Width = 32
      Height = 24
      Hint = 'Files opened recently'
      Caption = '...'
      OnClick = RecentClick
    end
    object BtnSave: TSpeedButton
      Left = 504
      Top = 0
      Width = 32
      Height = 24
      Hint = 'Save (Ctrl+S).  Save as: Ctrl+Shift+S'
      Caption = 'Save'
      OnClick = SaveClick
    end
    object BtnPdf: TSpeedButton
      Left = 544
      Top = 0
      Width = 32
      Height = 24
      Hint = 'Save as PDF (Ctrl+P)'
      Caption = 'PDF'
      OnClick = PdfClick
    end
    object BtnOutline: TSpeedButton
      Left = 592
      Top = 0
      Width = 32
      Height = 24
      Hint = 'Outline: the headings, down the side (Ctrl+Shift+O)'
      AllowAllUp = True
      GroupIndex = 3
      Caption = 'Outline'
      OnClick = OutlineClick
    end
    object BtnZoomOut: TSpeedButton
      Left = 640
      Top = 0
      Width = 32
      Height = 24
      Hint = 'Smaller text'
      Caption = '-'
      OnClick = ZoomOutClick
    end
    object BtnZoom: TSpeedButton
      Left = 680
      Top = 0
      Width = 48
      Height = 24
      Hint = 'Back to 100% (Ctrl+0)'
      Caption = '100%'
      OnClick = ZoomResetClick
    end
    object BtnZoomIn: TSpeedButton
      Left = 736
      Top = 0
      Width = 32
      Height = 24
      Hint = 'Larger text (also Ctrl+mouse wheel in View)'
      Caption = '+'
      OnClick = ZoomInClick
    end
    object BtnTheme: TSpeedButton
      Left = 784
      Top = 0
      Width = 32
      Height = 24
      Hint = 'Switch between the light and the dark theme'
      Caption = 'Dark'
      OnClick = ThemeClick
    end
    object BtnHelp: TSpeedButton
      Left = 1012
      Top = 0
      Width = 32
      Height = 24
      Hint = 'Guide: what Markdown is shown, and the keys (F1)'
      Anchors = [akTop, akRight]
      Caption = '?'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
      OnClick = HelpClick
    end
    object BtnClose: TSpeedButton
      Left = 1052
      Top = 0
      Width = 32
      Height = 24
      Hint = 'Close NowYouSee.md'
      Anchors = [akTop, akRight]
      Caption = 'Close'
      OnClick = CloseClick
    end
  end
  object EditBar: TPanel
    Left = 8
    Top = 40
    Width = 1084
    Height = 32
    Align = alTop
    BevelOuter = bvNone
    DoubleBuffered = True
    ParentBackground = False
    ParentDoubleBuffered = False
    TabOrder = 1
    object BtnUndo: TSpeedButton
      Left = 0
      Top = 0
      Width = 32
      Height = 24
      Hint = 'Undo (Ctrl+Z)'
      Caption = 'Undo'
      Enabled = False
      OnClick = UndoClick
    end
    object BtnRedo: TSpeedButton
      Left = 40
      Top = 0
      Width = 32
      Height = 24
      Hint = 'Redo (Ctrl+Y)'
      Caption = 'Redo'
      Enabled = False
      OnClick = RedoClick
    end
    object BtnH1: TSpeedButton
      Left = 88
      Top = 0
      Width = 32
      Height = 24
      Hint = 'Heading 1: marks the line with #'
      Caption = 'H1'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
      OnClick = FormatClick
    end
    object BtnH2: TSpeedButton
      Tag = 1
      Left = 128
      Top = 0
      Width = 32
      Height = 24
      Hint = 'Heading 2: marks the line with ##'
      Caption = 'H2'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
      OnClick = FormatClick
    end
    object BtnH3: TSpeedButton
      Tag = 2
      Left = 168
      Top = 0
      Width = 32
      Height = 24
      Hint = 'Heading 3: marks the line with ###'
      Caption = 'H3'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
      OnClick = FormatClick
    end
    object BtnBold: TSpeedButton
      Tag = 3
      Left = 216
      Top = 0
      Width = 32
      Height = 24
      Hint = 'Bold (Ctrl+B)'
      Caption = 'B'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
      OnClick = FormatClick
    end
    object BtnItalic: TSpeedButton
      Tag = 4
      Left = 256
      Top = 0
      Width = 32
      Height = 24
      Hint = 'Italic (Ctrl+I)'
      Caption = 'I'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = [fsItalic]
      ParentFont = False
      OnClick = FormatClick
    end
    object BtnStrike: TSpeedButton
      Tag = 5
      Left = 296
      Top = 0
      Width = 32
      Height = 24
      Hint = 'Strikethrough'
      Caption = 'S'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = [fsStrikeOut]
      ParentFont = False
      OnClick = FormatClick
    end
    object BtnCode: TSpeedButton
      Tag = 6
      Left = 336
      Top = 0
      Width = 32
      Height = 24
      Hint = 'Inline code'
      Caption = '<>'
      OnClick = FormatClick
    end
    object BtnLink: TSpeedButton
      Tag = 7
      Left = 384
      Top = 0
      Width = 32
      Height = 24
      Hint = 'Link: the selection becomes the link text'
      Caption = 'Link'
      OnClick = FormatClick
    end
    object BtnImage: TSpeedButton
      Tag = 8
      Left = 424
      Top = 0
      Width = 32
      Height = 24
      Hint = 'Image: the selection becomes its description'
      Caption = 'Img'
      OnClick = FormatClick
    end
    object BtnQuote: TSpeedButton
      Tag = 9
      Left = 472
      Top = 0
      Width = 32
      Height = 24
      Hint = 'Quote: marks the selected lines with >'
      Caption = 'Quote'
      OnClick = FormatClick
    end
    object BtnList: TSpeedButton
      Tag = 10
      Left = 512
      Top = 0
      Width = 32
      Height = 24
      Hint = 'Bullet list'
      Caption = 'List'
      OnClick = FormatClick
    end
    object BtnNumber: TSpeedButton
      Tag = 11
      Left = 552
      Top = 0
      Width = 32
      Height = 24
      Hint = 'Numbered list'
      Caption = '1.'
      OnClick = FormatClick
    end
    object BtnTask: TSpeedButton
      Tag = 12
      Left = 592
      Top = 0
      Width = 32
      Height = 24
      Hint = 'Task list: a line with a box to tick'
      Caption = 'Task'
      OnClick = FormatClick
    end
    object BtnFence: TSpeedButton
      Tag = 13
      Left = 640
      Top = 0
      Width = 32
      Height = 24
      Hint = 'Code block: puts the selection between ``` lines'
      Caption = '```'
      OnClick = FormatClick
    end
    object BtnTable: TSpeedButton
      Tag = 14
      Left = 680
      Top = 0
      Width = 32
      Height = 24
      Hint = 'Table: inserts an empty two-column table'
      Caption = 'Table'
      OnClick = FormatClick
    end
    object BtnRule: TSpeedButton
      Tag = 15
      Left = 720
      Top = 0
      Width = 32
      Height = 24
      Hint = 'Rule: a line across the page'
      Caption = #8212
      OnClick = FormatClick
    end
  end
  object FindBar: TPanel
    Left = 8
    Top = 72
    Width = 1084
    Height = 32
    Align = alTop
    BevelOuter = bvNone
    DoubleBuffered = True
    ParentBackground = False
    ParentDoubleBuffered = False
    TabOrder = 4
    Visible = False
    DesignSize = (
      1084
      32)
    object BtnFindPrev: TSpeedButton
      Left = 224
      Top = 0
      Width = 32
      Height = 24
      Hint = 'Previous match (Shift+F3)'
      Caption = 'Prev'
      OnClick = FindPrevClick
    end
    object BtnFindNext: TSpeedButton
      Left = 264
      Top = 0
      Width = 32
      Height = 24
      Hint = 'Next match (F3, or Enter in the find box)'
      Caption = 'Next'
      OnClick = FindNextClick
    end
    object BtnFindCase: TSpeedButton
      Left = 304
      Top = 0
      Width = 32
      Height = 24
      Hint = 'Match upper and lower case exactly'
      AllowAllUp = True
      GroupIndex = 2
      Caption = 'Aa'
    end
    object BtnReplace: TSpeedButton
      Left = 576
      Top = 0
      Width = 88
      Height = 24
      Hint = 'Replace this match and go to the next'
      Caption = 'Replace'
      OnClick = ReplaceClick
    end
    object BtnReplaceAll: TSpeedButton
      Left = 672
      Top = 0
      Width = 88
      Height = 24
      Hint = 'Replace every match'
      Caption = 'All'
      OnClick = ReplaceAllClick
    end
    object LblFind: TLabel
      Left = 776
      Top = 0
      Width = 260
      Height = 24
      Anchors = [akLeft, akTop, akRight]
      AutoSize = False
      Transparent = True
      Layout = tlCenter
    end
    object BtnFindClose: TSpeedButton
      Left = 1052
      Top = 0
      Width = 32
      Height = 24
      Hint = 'Close find (Esc)'
      Anchors = [akTop, akRight]
      Caption = 'x'
      OnClick = FindCloseClick
    end
    object FindFrame: TPanel
      Left = 0
      Top = 0
      Width = 216
      Height = 24
      BevelOuter = bvNone
      Padding.Left = 1
      Padding.Top = 1
      Padding.Right = 1
      Padding.Bottom = 1
      ParentBackground = False
      TabOrder = 0
      object FindFill: TPanel
        Left = 1
        Top = 1
        Width = 214
        Height = 22
        Align = alClient
        BevelOuter = bvNone
        ParentBackground = False
        TabOrder = 0
        object EdFind: TEdit
          AlignWithMargins = True
          Left = 6
          Top = 3
          Width = 204
          Height = 17
          Margins.Left = 6
          Margins.Right = 4
          Margins.Bottom = 2
          Align = alClient
          BorderStyle = bsNone
          TabOrder = 0
          TextHint = 'Find'
          OnChange = FindChange
          OnKeyDown = FindKeyDown
          OnKeyPress = FindKeyPress
        end
      end
    end
    object ReplaceFrame: TPanel
      Left = 352
      Top = 0
      Width = 216
      Height = 24
      BevelOuter = bvNone
      Padding.Left = 1
      Padding.Top = 1
      Padding.Right = 1
      Padding.Bottom = 1
      ParentBackground = False
      TabOrder = 1
      object ReplaceFill: TPanel
        Left = 1
        Top = 1
        Width = 214
        Height = 22
        Align = alClient
        BevelOuter = bvNone
        ParentBackground = False
        TabOrder = 0
        object EdReplace: TEdit
          AlignWithMargins = True
          Left = 6
          Top = 3
          Width = 204
          Height = 17
          Margins.Left = 6
          Margins.Right = 4
          Margins.Bottom = 2
          Align = alClient
          BorderStyle = bsNone
          TabOrder = 0
          TextHint = 'Replace with'
          OnKeyDown = FindKeyDown
          OnKeyPress = FindKeyPress
        end
      end
    end
  end
  object StatusFrame: TPanel
    AlignWithMargins = True
    Left = 8
    Top = 764
    Width = 1084
    Height = 28
    Margins.Left = 0
    Margins.Top = 8
    Margins.Right = 0
    Margins.Bottom = 0
    Align = alBottom
    BevelOuter = bvNone
    ParentBackground = False
    TabOrder = 3
    object StatusPanel: TPanel
      Left = 0
      Top = 0
      Width = 1084
      Height = 28
      Align = alClient
      BevelOuter = bvNone
      ParentBackground = False
      TabOrder = 0
      object LblPath: TLabel
        AlignWithMargins = True
        Left = 10
        Top = 0
        Width = 772
        Height = 28
        Margins.Left = 10
        Margins.Top = 0
        Margins.Right = 10
        Margins.Bottom = 0
        Align = alClient
        AutoSize = False
        Caption = 'Untitled'
        EllipsisPosition = epPathEllipsis
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clGray
        Font.Height = -12
        Font.Name = 'Segoe UI'
        Font.Style = []
        ParentFont = False
        ShowAccelChar = False
        Transparent = True
        Layout = tlCenter
      end
      object LblState: TLabel
        AlignWithMargins = True
        Left = 792
        Top = 0
        Width = 70
        Height = 28
        Margins.Left = 0
        Margins.Top = 0
        Margins.Right = 10
        Margins.Bottom = 0
        Align = alRight
        Alignment = taRightJustify
        AutoSize = False
        Transparent = True
        Layout = tlCenter
      end
      object LblEnc: TLabel
        AlignWithMargins = True
        Left = 872
        Top = 0
        Width = 70
        Height = 28
        Hint = 'How the file is stored. Save keeps it.'
        Margins.Left = 0
        Margins.Top = 0
        Margins.Right = 10
        Margins.Bottom = 0
        Align = alRight
        Alignment = taRightJustify
        AutoSize = False
        Caption = 'UTF-8'
        Transparent = True
        Layout = tlCenter
      end
      object LblPos: TLabel
        AlignWithMargins = True
        Left = 952
        Top = 0
        Width = 120
        Height = 28
        Margins.Left = 0
        Margins.Top = 0
        Margins.Right = 10
        Margins.Bottom = 0
        Align = alRight
        Alignment = taRightJustify
        AutoSize = False
        Caption = 'View'
        Transparent = True
        Layout = tlCenter
      end
    end
  end
  object Host: TPanel
    AlignWithMargins = True
    Left = 8
    Top = 104
    Width = 1084
    Height = 652
    Margins.Left = 0
    Margins.Top = 0
    Margins.Right = 0
    Margins.Bottom = 0
    Align = alClient
    BevelOuter = bvNone
    DoubleBuffered = True
    Padding.Left = 1
    Padding.Top = 1
    Padding.Right = 1
    Padding.Bottom = 1
    ParentBackground = False
    ParentDoubleBuffered = False
    TabOrder = 2
    object FailLabel: TLabel
      Left = 1
      Top = 1
      Width = 1082
      Height = 650
      Align = alClient
      Alignment = taCenter
      AutoSize = False
      Caption = 
        'The view needs the Microsoft Edge WebView2 Runtime, and WebView2' +
        'Loader.dll beside NowYouSee.exe.'
      Transparent = False
      Layout = tlCenter
      Visible = False
      WordWrap = True
      ExplicitTop = -1
    end
  end
  object OpenDialog: TOpenDialog
    Filter = 
      'Markdown (*.md;*.markdown;*.txt)|*.md;*.markdown;*.txt|All files' +
      ' (*.*)|*.*'
    Options = [ofFileMustExist, ofEnableSizing]
    Left = 24
    Top = 160
  end
  object SaveDialog: TSaveDialog
    DefaultExt = 'md'
    Filter = 
      'Markdown (*.md;*.markdown;*.txt)|*.md;*.markdown;*.txt|All files' +
      ' (*.*)|*.*'
    Options = [ofOverwritePrompt, ofEnableSizing]
    Left = 112
    Top = 160
  end
end
