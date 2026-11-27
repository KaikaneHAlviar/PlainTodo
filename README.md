# PlainTodo

A minimal, transparent desktop to-do list for [Rainmeter](https://www.rainmeter.net/), inspired by JaxCore’s Plaintext skin. Designed to sit beneath system readings or work as a standalone widget.

![PlainTodo Example](./@Resources/Examples/example1.png)

## Features

- Add tasks through an expanding, word-wrapped text field.
- Complete tasks with a checkbox or delete them with `x`; remaining tasks move up automatically.
- Long tasks wrap with a hanging indent, and tasks are saved locally between sessions.
- Automatically capitalize the first lowercase letter; supports up to 40 tasks and 1,000 input characters per task.
- Optional 24-dash divider and customizable typography, colors and spacing.

## Installation

1. Install Rainmeter on Windows if needed.
2. Download or clone this repository, then place the folder containing `PlainTodo.ini` and `@Resources` in `Documents\Rainmeter\Skins\PlainTodo\` (or your configured skins directory).
3. Open Rainmeter Manage, select **Refresh all**, and load `PlainTodo.ini`.
4. Position the skin on your desktop.

Click `...` to add a task, Enter to save, or Escape to cancel. Middle-click `...` to use Rainmeter’s legacy single-line input instead. Clicking away from the expanding editor cancels unsaved text. No third-party plugins are required; the expanding editor uses Windows PowerShell and WinForms via Rainmeter’s RunCommand plugin.

## Configuration

Right-click the skin, select **Edit skin**, and edit the `[Variables]` section in `PlainTodo.ini`. Save and refresh the skin to apply changes.

| Setting | Default | Description |
| --- | --- | --- |
| `ShowDivider` | `True` | Show the 24-dash divider; set to `False` to hide it and remove its reserved row. |
| `FontFace` | `Consolas` | Display font family. |
| `FontSize` | `(12*1.3)` | Display font size. |
| `FontWeight` | `100` | Display font weight. |
| `TextColor` | `150,150,150,255` | Text, delete marks, dots and divider color (RGBA). |
| `AccentColor` | `200,200,200,255` | Checkbox outline color (RGBA). |
| `SkinWidth` | `370` | Widget width in pixels. |
| `RowHeight` | `24` | Minimum task row height in pixels. |
| `BoxSize` | `12` | Checkbox size in pixels. |
| `BoxRadius` | `2` | Checkbox corner radius. |
| `TextGap` | `9` | Gap between checkbox and task text. |
| `InputBackground` | `53,61,60,255` | Legacy input background (RGBA). |
| `InputLimit` | `1000` | Maximum characters in the input editor. |

For example, to hide the divider and make the list narrower:

```ini
ShowDivider=False
SkinWidth=320
```

Wrapped rows are sized dynamically by `@Resources/Tasks.lua`. To fine-tune vertical spacing, adjust the `math.max(rowHeight, h - 3)` expression in `Render()`; avoid reducing it enough to overlap wrapped lines. The expanding editor’s font and colors are defined separately in `@Resources/Editor.ps1`.

## Local storage

Tasks are stored in `@Resources/Tasks.txt`, one per line. Back up this file before replacing or updating the skin. The included file contains example tasks; remove them through the widget or edit the file while the skin is unloaded.

## Credits

Inspired by JaxCore’s Plaintext skin. PlainTodo is an independent skin and is not affiliated with JaxCore.
