# Toolbar icons

Each file is one flat black shape on a transparent background, 64 by 64 pixels. The program
scales it down and draws it in the color of the button's text, so one file serves the light
and the dark theme. `../Nys.Icons.rc` compiles the files into the program, and
`../Nys.Chrome.pas` draws them.

To add an icon: put the PNG here, add a line to `Nys.Icons.rc`, and give a button its name in
`TMainForm.AssignIcons`.

## Where they come from

From Font Awesome 4 by Dave Gandy (https://fontawesome.com/v4/), SIL Open Font License 1.1.
These are PNG renderings of its glyphs, unchanged apart from the file name:

| File | Font Awesome name | Used for |
|---|---|---|
| `view.png` | eye | View |
| `edit.png` | edit (pencil-square-o) | Edit |
| `split.png` | columns | Split |
| `back.png` | arrow-left | Back |
| `forward.png` | arrow-right | Forward |
| `recent.png` | history | Recent files |
| `outline.png` | bars | Outline |
| `new.png` | file-o | New |
| `open.png` | folder-open-o | Open |
| `save.png` | floppy-o | Save |
| `pdf.png` | file-pdf-o | Save as PDF |
| `theme.png` | adjust | Light or dark theme |
| `close.png` | close (times) | Close, and close the find bar |
| `code.png` | code | Inline code |
| `link.png` | chain (link) | Link |
| `image.png` | file-image-o | Image |
| `task.png` | check-square | Task |
| `fence.png` | file-code-o | Code fence |
| `prev.png` | chevron-up | Previous match |
| `next.png` | chevron-down | Next match |

Drawn for this program, MIT like the rest of it, in the same weight as the others:

| File | Used for |
|---|---|
| `quote.png` | Quote |
| `list.png` | Bullet list |
| `number.png` | Numbered list |
| `table.png` | Table |
| `rule.png` | Horizontal rule |
| `undo.png` | Undo |
| `redo.png` | Redo |
