# command-pad.plugin.zsh
# A small ZLE plugin that gives zsh a modern command input workflow:
# - multi-line command buffers
# - "Enter accepts when complete, otherwise inserts a newline"
# - Alt-Enter always inserts a newline
# - Ctrl-X Ctrl-E / Alt-E open the current command in $VISUAL/$EDITOR
# - convenient word/line editing bindings
#
# Install:
#   source /path/to/command-pad.plugin.zsh
#
# Optional settings before sourcing:
#   COMMAND_PAD_EDITOR="$VISUAL"         # editor used by command-pad-command
#   COMMAND_PAD_BINDINGS=0                # define widgets but do not bind keys
#   COMMAND_PAD_ACCEPT_INCOMPLETE=0       # do not auto-newline incomplete commands

emulate -L zsh
setopt extendedglob

: ${COMMAND_PAD_BINDINGS:=1}
: ${COMMAND_PAD_ACCEPT_INCOMPLETE:=1}

# Return 0 when the buffer is syntactically complete enough to execute.
# We delegate to zsh's parser instead of trying to count quotes/brackets by hand.
_command_pad_buffer_complete() {
  local source_name='command-pad-buffer-check'
  local err

  # Empty/whitespace-only commands are complete.
  [[ -z ${${BUFFER//$'\n'/ }##[[:space:]]#} ]] && return 0

  err=$(zsh -n -c "$BUFFER" 2>&1)
  local parse_status=$?

  case $parse_status in
    0) return 0 ;;
    *)
      # zsh reports incomplete input as a parse error ending in a continuation-ish
      # condition. These patterns cover common open quote/brace/pipe/subshell cases.
      if [[ $err == *"parse error near"* ]] || \
         [[ $err == *"unmatched"* ]] || \
         [[ $err == *"unexpected EOF"* ]] || \
         [[ $BUFFER == *'\\' ]] || \
         [[ $BUFFER == *'|' ]] || \
         [[ $BUFFER == *'&&' ]] || \
         [[ $BUFFER == *'||' ]] || \
         [[ $BUFFER == *'do' ]] || \
         [[ $BUFFER == *'then' ]] || \
         [[ $BUFFER == *'{' ]] || \
         [[ $BUFFER == *'('* ]]; then
        return 1
      fi
      return 0
      ;;
  esac
}

# Enter: accept if the command parses; otherwise keep editing on the next line.
command-pad-accept-line() {
  if [[ $COMMAND_PAD_ACCEPT_INCOMPLETE == 1 ]] && ! _command_pad_buffer_complete; then
    LBUFFER+=$'\n'
  else
    zle accept-line
  fi
}
zle -N command-pad-accept-line

# Alt-Enter: always insert a literal newline in the command buffer.
command-pad-insert-newline() {
  LBUFFER+=$'\n'
}
zle -N command-pad-insert-newline

# Open the whole current command buffer in an external editor, then put the edited
# text back into zle. This is the closest terminal-native equivalent to a graphical shell's
# rich command input box.
command-pad-command() {
  local editor=${COMMAND_PAD_EDITOR:-${VISUAL:-${EDITOR:-vi}}}
  local tmpdir tmpfile editor_status content

  tmpdir=${TMPDIR:-/tmp}
  tmpfile=$(mktemp "${tmpdir%/}/command-pad.XXXXXX.zsh") || return 1
  print -rn -- "$BUFFER" >| "$tmpfile"

  # Leave zle cleanly while the editor owns the terminal.
  zle -I
  command ${=editor} "$tmpfile"
  editor_status=$?

  if (( editor_status == 0 )); then
    content=$(<"$tmpfile")
    BUFFER=$content
    CURSOR=${#BUFFER}
  fi

  command rm -f -- "$tmpfile"
  zle reset-prompt
  return $editor_status
}
zle -N command-pad-command

# Select the entire command buffer as an active zle region.
command-pad-select-buffer() {
  MARK=0
  CURSOR=${#BUFFER}
  REGION_ACTIVE=1
}
zle -N command-pad-select-buffer

# Duplicate the current logical line inside a multi-line command buffer.
command-pad-duplicate-line() {
  local left=$LBUFFER right=$RBUFFER line_start line_end line
  line_start=${left%$'\n'*}
  if [[ $line_start == $left ]]; then
    line_start=0
  else
    line_start=$((${#line_start} + 1))
  fi

  line_end=${right%%$'\n'*}
  line=${BUFFER:$line_start:$((${#left} - line_start))}$line_end
  LBUFFER+=$'\n'$line
}
zle -N command-pad-duplicate-line

# Kill from cursor to the start/end of the whole command buffer.
command-pad-kill-buffer-left() {
  zle backward-kill-line
  while (( CURSOR > 0 )); do zle backward-kill-line; done
}
zle -N command-pad-kill-buffer-left

command-pad-kill-buffer-right() {
  zle kill-line
  while (( CURSOR < ${#BUFFER} )); do zle kill-line; done
}
zle -N command-pad-kill-buffer-right

# Optional default bindings. They are conservative and easy to override later.
if [[ $COMMAND_PAD_BINDINGS == 1 ]]; then
  # Enter behaves like a graphical shell: execute complete commands, newline incomplete ones.
  bindkey '^M' command-pad-accept-line

  # Alt-Enter / Esc Enter: force a new line.
  bindkey '^[^M' command-pad-insert-newline

  # External rich editor.
  bindkey '^X^E' command-pad-command
  bindkey '^[e' command-pad-command

  # Buffer selection/duplication helpers.
  bindkey '^X^A' command-pad-select-buffer
  bindkey '^[D' command-pad-duplicate-line

  # More modern movement/editing defaults.
  bindkey '^[[1;5C' forward-word      # Ctrl-Right
  bindkey '^[[1;5D' backward-word     # Ctrl-Left
  bindkey '^[f' forward-word          # Alt-f
  bindkey '^[b' backward-word         # Alt-b
  bindkey '^A' beginning-of-line
  bindkey '^E' end-of-line
  bindkey '^U' command-pad-kill-buffer-left
  bindkey '^K' command-pad-kill-buffer-right
fi
