# NowYouSee.md sample

This page shows every kind of Markdown that NowYouSee.md displays. Press **Ctrl+E** to switch
to Edit and see how each part is written, then **Ctrl+E** again to come back.

It is also the built-in guide: press **F1**, or the **?** button, to open it at any time. It
opens as an untitled copy, so you can change it freely.

## Keys

| Key | What it does |
|---|---|
| Ctrl+E | Switch between View and Edit |
| Ctrl+Shift+E | Split: edit on the left, the page on the right |
| Ctrl+Shift+O | Outline: the headings, down the side |
| Alt+Left / Alt+Right | Back / forward through the files you have opened |
| Ctrl+N | New, empty document |
| Ctrl+O | Open a file |
| Ctrl+S | Save |
| Ctrl+Shift+S | Save under another name |
| Ctrl+P | Save as PDF |
| Ctrl+F | Find and replace, in Edit. In View, the page's own find |
| F3 / Shift+F3 | Next / previous match |
| Ctrl+B / Ctrl+I | Bold / italic, in Edit |
| Ctrl+Z / Ctrl+Y | Undo / redo, in Edit |
| Ctrl+0 | Zoom back to 100% |
| Ctrl+mouse wheel | Zoom the page, in View |
| F1 | This guide |

## Three ways to look at a file

- **View** shows the page.
- **Edit** shows the Markdown it is written in.
- **Split** shows both. Type on the left, and the page on the right follows a moment later
  and stays level with the editor as you scroll.

The **outline** lists the headings down the left side in all three. Click one to go there.

## Headings

A line that starts with one to six `#` marks is a heading. One mark is the largest.

### A third-level heading

#### A fourth-level heading

## Text

Plain text runs together into a paragraph. A blank line starts a new one.

Put marks around words to style them: **bold**, *italic*, ***both***, ~~strikethrough~~, and
`inline code`. The Bold, Italic, Strikethrough and Code buttons add the marks around the
selection, and take them off again on a second press.

End a line with a backslash\
to break the line without starting a new paragraph.

A backslash also shows a mark as itself: \*not italic\*, \# not a heading.

## Links and images

- A link with its own text: [the CommonMark site](https://commonmark.org)
- A bare address becomes a link: https://github.com
- A link to another Markdown file opens that file in this window. **Alt+Left** goes back. A web link opens in your browser.
- A link to a heading of this page: [down to the tables](#tables)

An image is written like a link with `!` in front. The text in brackets is shown if the picture
cannot be found:

```markdown
![A cat asleep on a keyboard](pictures/cat.png)
```

The address can be a web address, or a path relative to the file you have open.

## Lists

A bullet list:

- Apples
- Pears
  - Conference
  - Comice
- Plums

A numbered list:

1. Open the file
2. Change it
3. Save it

A task list. The boxes show whether each one is done:

- [x] Write the first draft
- [x] Check the spelling
- [ ] Send it

The list buttons mark every selected line, and one kind of list replaces another.

## Quotes

> A line that starts with `>` is a quote.
> It can run over several lines.
>
> > And a quote can hold another quote.

## Code

Three backticks on a line of their own start and end a block of code. Name the language after
the opening backticks if you like:

```pascal
procedure Greet(const Name: string);
begin
  Writeln('Hello, ', Name);
end;
```

Nothing inside a code block is treated as Markdown, so `**this**` stays as typed there.

Code in a language the program knows is colored: comments, text in quotes, numbers and the
language's own words. That covers Pascal, C and C++, C#, Java, JavaScript and TypeScript, Go,
Rust, Swift, Kotlin, PHP, Python, Ruby, Lua, shell, PowerShell, batch files, SQL, JSON, YAML,
TOML, INI, XML and HTML, CSS, and diffs.

```json
{ "name": "NowYouSee.md", "small": true, "modes": 3 }
```

## Notes that stand out

A quote whose first line is `[!NOTE]`, `[!TIP]`, `[!IMPORTANT]`, `[!WARNING]` or `[!CAUTION]`
becomes a box, as on GitHub:

> [!TIP]
> Press Ctrl+Shift+E to try these while you watch the page.

> [!WARNING]
> Saving writes over the file. The version before is kept beside it as a `.bak` file.

## Footnotes

Put `[^name]` where the mark belongs[^1], and the note itself on a line of its own that starts
with `[^name]:`. The notes are collected at the end of the page, and each links back.[^back]

[^1]: This is the first footnote. It can use **bold**, `code` and [links](https://commonmark.org).
[^back]: Click the arrow at the end of a note to return to where you were reading.

## Front matter

Some files begin with a block of settings between two `---` lines, for the program that
publishes them. It is shown as a small box at the top of the page, not as text:

```yaml
---
title: My page
tags: [notes, draft]
---
```

## Tables

Cells are divided by `|`. The second row divides the heading from the rest, and its colons set
which way each column lines up.

| Fruit | Colour | Price |
|:---|:---:|---:|
| Apple | Red | 0.40 |
| Pear | Green | 0.55 |
| Plum | Purple | 0.25 |

## Rules

Three dashes on a line of their own draw a line across the page:

---

That is everything. Press **Ctrl+N** for an empty page of your own, or **Ctrl+O** to open a file.
