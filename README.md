# NowYouSee.md

A small Markdown viewer and editor for Windows. It opens on the rendered page. **View**,
**Edit** and **Split** switch in place on the same text, and the file is written only when
you save.

![The rendered page, in View](docs/images/view.png)

## The basics

1. Open a Markdown file: **Ctrl+O**, drop it onto the window, or pass it on the command line
   (`NowYouSee.exe notes.md`). You see the rendered page.
2. Press **Ctrl+E**, or the **Edit** button, to change it. The format bar appears, and the
   Markdown marks are colored so they stand apart from your words.
3. Press **Ctrl+S** to save, and **Ctrl+E** to go back to the page.

Hold the mouse over any button to see what it does and its key. Press **F1**, or the **?**
button, for the built-in guide: a page that shows every kind of Markdown the program
displays, and lists the keys. The same page is [docs/Sample.md](docs/Sample.md).

![The same file in Edit](docs/images/edit.png)

**Split** shows both: type on the left, and the page on the right follows. The outline of
headings is down the left side.

![Split, with the outline](docs/images/split.png)

Find and replace, and the dark theme:

![Find and replace in the dark theme](docs/images/find-dark.png)

## Use it

- **View** shows the rendered page. Web links open in your browser. A link to another
  Markdown file opens that file here.
- **Split** (Ctrl+Shift+E) shows the source on the left and the page on the right. The page
  changes a moment after you stop typing, and stays level with the editor as you scroll.
  Drag the bar between them to give one side more room.
- The **outline** (Ctrl+Shift+O) lists the headings down the left side. Click one to go to it.
- **Back** and **Forward** (Alt+Left, Alt+Right) go through the files you have opened, each
  at the place you left it. The button beside Open lists the files opened recently.
- Code blocks are colored for the common languages. Front matter, footnotes, and GitHub's
  `> [!NOTE]` boxes are shown as they are on GitHub.
- **Save as PDF** (Ctrl+P) writes the page as a PDF, where you choose: the page as View
  shows it, on Letter paper, in the light colors.
- **Edit** shows the source. Markdown syntax is drawn in blue and your own words in black, so
  the marks are easy to tell from the text. Code has a shaded background.
- Switching keeps your place: Edit opens at the part of the page you were reading, and View
  scrolls to the line you were editing.
- Bold, italic, strikethrough and inline code go around the selection, and come off again when
  you press the same button a second time.
- Headings, quote, lists and task mark whole lines at the start of the line, wherever the
  caret is. They also come off on a second press, and one kind of list mark replaces another.
- Code fence, table and rule go on lines of their own, with a blank line around them, even
  when the caret is in the middle of a sentence.
- **Find and replace** (Ctrl+F) works in Edit. In View, Ctrl+F is the page's own find.
- Files are read as UTF-8 or UTF-16. A file that is neither is read as ANSI, the Windows code
  page. Saving keeps the file's encoding, line endings, and byte order mark. The status bar
  shows the encoding.
- Each save keeps the previous version beside the file as `<name>.bak`. Saving when nothing
  has changed writes nothing, so the backup is always a different version.
- If another program changes the open file, it is read again, at the same place. If you have
  unsaved edits, you are asked first, and Save asks before it writes over the other version.

| Key | Action |
|---|---|
| Ctrl+E | Switch between View and Edit |
| Ctrl+Shift+E | Split: the source and the page side by side |
| Ctrl+Shift+O | Show or hide the outline |
| Alt+Left / Alt+Right | Back / forward through the files opened |
| Ctrl+N | New, empty document |
| Ctrl+O | Open |
| Ctrl+S | Save |
| Ctrl+Shift+S | Save as |
| Ctrl+P | Save as PDF |
| Ctrl+F or Ctrl+H | Find and replace, in Edit |
| Ctrl+B / Ctrl+I | Bold / italic, in Edit |
| Ctrl+Z / Ctrl+Y | Undo / redo, in Edit |
| F1 | The built-in guide |
| F3 / Shift+F3 | Next / previous match |
| Esc | Close the find bar |
| Tab / Shift+Tab | Indent / unindent the selected lines |
| Ctrl+mouse wheel | Zoom the page in View |
| Ctrl+0 | Zoom back to 100% (or click the percentage) |

Settings are kept in `%APPDATA%\NowYouSee\settings.json`: the theme (`light` or `dark`), the
zoom, where the window was, whether the outline is shown, and the recent files. The file is
created on first run.

## Build it

Delphi 12 or later, with the VCL and the Win64 compiler.

```
powershell -ExecutionPolicy Bypass -File tools\build-delphi.ps1
```

The script fetches the two third-party pieces that are not in this repository (see below),
builds `src\delphi\NowYouSee.dproj`, and leaves `NowYouSee.exe` with `WebView2Loader.dll`
beside it in `src\delphi\Win64\Release`. Add `-Config Debug` for a debug build.

To build in the IDE, run `tools\fetch-nocommit.ps1` once, then open
`src\delphi\NowYouSee.dproj`. Nothing needs installing into the IDE: the editor control is
created in code, and the project finds its source by search path.

The script looks for Delphi 12 (Studio 23.0) and then Delphi 13 (Studio 37.0) under
`Program Files (x86)`. The command-line build was verified on Delphi 13.

The program needs the Microsoft Edge WebView2 Runtime to show the rendered page. Windows 11
has it. Without it, Edit still works.

## What is in this repository

| Path | What it is | License |
|---|---|---|
| `src/delphi` | The program: the form, the button drawing, the Markdown highlighter | MIT, ours |
| `src/delphi/icons` | The toolbar icons: 20 from [Font Awesome 4](https://fontawesome.com/v4/), 7 drawn here | SIL OFL 1.1, and MIT for ours |
| `src/core` | Settings, the document, the edit commands, Markdown to HTML, the colors for code. No VCL in these units. | MIT, ours |
| `docs` | The sample page, which is also the built-in guide, and the pictures in this file | MIT, ours |
| `src/markdown` | [MarkdownProcessor](https://github.com/EtheaDev/MarkdownProcessor) by Ethea S.r.l., an unmodified copy | Apache 2.0 |
| `tools` | The build and fetch scripts | MIT, ours |

Two more pieces are needed to build, and are deliberately **not** in this repository. They
are downloaded into `no-commit/`, which git ignores:

| Piece | What it is | License | Why it is not committed |
|---|---|---|---|
| [TurboPack SynEdit](https://github.com/TurboPack/SynEdit) | The edit control | MPL 1.1 | A large upstream project under a different license. We compile it unmodified from a pinned commit. |
| `WebView2Loader.dll` | Microsoft's loader for the WebView2 Runtime | BSD-3-Clause | A binary. |

Also used, and part of Delphi rather than this repository: the VCL, including `TEdgeBrowser`.

Where to read more:

- [DEPENDENCIES.md](DEPENDENCIES.md): what is in `no-commit/`, the pinned versions, and how to fetch it.
- [CREDITS.md](CREDITS.md): the third-party notices. This file goes with any copy of the program you give away.
- [license-info/LICENSES.md](license-info/LICENSES.md): the rules this repository follows for third-party code.

## License

[MIT](LICENSE) for everything written here. Third-party code keeps its own license, as listed
above. Provided as is, without warranty of any kind.
