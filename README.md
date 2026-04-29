# command-pad

A small zsh plugin that makes command entry feel more like a graphical shell's command input box while staying inside normal terminal zsh/ZLE.

## Features

- Multi-line command buffers.
- `Enter` executes complete commands, but inserts a newline for incomplete commands such as open quotes, pipes, `&&`, `then`, `do`, etc.
- `Alt-Enter` always inserts a newline.
- `Ctrl-X Ctrl-E` or `Alt-E` opens the current command in `$VISUAL`, `$EDITOR`, or `vi`.
- Helpers for selecting the whole buffer, duplicating a line, and killing the whole buffer left/right.
- Conservative default word movement bindings.

## Install

Clone or copy this directory, then source the plugin from `~/.zshrc`:

```zsh
source /path/to/command-pad/command-pad.plugin.zsh
```

With plugin managers:

```zsh
# zinit
zinit light /path/to/command-pad

# antigen
antigen bundle /path/to/command-pad

# oh-my-zsh custom plugin
mkdir -p ~/.oh-my-zsh/custom/plugins/command-pad
cp command-pad.plugin.zsh ~/.oh-my-zsh/custom/plugins/command-pad/command-pad.plugin.zsh
# then add `command-pad` to plugins=(...)
```

## Key bindings

| Key | Action |
| --- | --- |
| `Enter` | Execute if command is complete; otherwise insert newline |
| `Alt-Enter` | Insert newline |
| `Ctrl-X Ctrl-E` | Edit current command in `$VISUAL`/`$EDITOR` |
| `Alt-E` | Edit current command in `$VISUAL`/`$EDITOR` |
| `Ctrl-X Ctrl-A` | Select whole command buffer |
| `Alt-D` | Duplicate current logical line |
| `Ctrl-U` | Kill from cursor to start of whole buffer |
| `Ctrl-K` | Kill from cursor to end of whole buffer |
| `Alt-F` / `Alt-B` | Move by word |
| `Ctrl-Right` / `Ctrl-Left` | Move by word in many terminals |

## Options

Set these before sourcing the plugin:

```zsh
# Use a specific external editor for rich command editing.
COMMAND_PAD_EDITOR='code --wait'

# Define widgets but skip default key bindings.
COMMAND_PAD_BINDINGS=0

# Keep normal Enter behavior even for incomplete commands.
COMMAND_PAD_ACCEPT_INCOMPLETE=0
```

## Notes

This cannot embed a graphical shell's GUI editor into a terminal. Instead, it uses zsh's line editor (ZLE) plus your external editor to provide a modern command composition workflow in any terminal.
