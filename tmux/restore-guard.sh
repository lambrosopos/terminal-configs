#!/usr/bin/env bash
# Stops tmux-continuum from auto-restoring the same save over and over when
# that restore takes the server down.
#
# When tmux-resurrect restores into a new server, it replaces the server's
# first pane and then kills the original. If the restored pane exits right
# away, the server is left with no sessions and quits. The next `tmux` launch
# restores the same save and quits again, and so on.
#
# Guard: when a new server starts with auto-restore on, leave a marker file
# and delete it once the server has stayed up for a while. If the marker is
# still there on the next start, the last restore killed the server, so this
# start skips the restore and the save it used is moved out of the way.
#
# Must run from .tmux.conf before TPM loads tmux-continuum.

marker="$HOME/.tmux/restore-pending"
grace_seconds=30

# Act only while the server is starting up (no sessions exist yet). A config
# reload (prefix + r) has sessions and never auto-restores.
[ "$(tmux list-sessions 2>/dev/null | wc -l)" -eq 0 ] || exit 0
[ "$(tmux show-option -gqv @continuum-restore)" = "on" ] || exit 0

if [ -f "$marker" ]; then
  rm -f "$marker"
  tmux set-option -g @continuum-restore off

  # Move the save that broke the restore aside so that later starts don't try it
  # again. The timestamped save files stay; only the `last` symlink is renamed.
  for dir in "$(tmux show-option -gqv @resurrect-dir)" \
             "$HOME/.tmux/resurrect" \
             "${XDG_DATA_HOME:-$HOME/.local/share}/tmux/resurrect"; do
    dir="${dir/#\~/$HOME}"
    if [ -n "$dir" ] && [ -L "$dir/last" ]; then
      mv -f "$dir/last" "$dir/last.crashed"
      break
    fi
  done

  # No client exists yet while the config loads, so show the message later.
  tmux run-shell -b "sleep 2; tmux display-message -d 15000 \
'Auto-restore skipped: the last restore exited tmux. Its save link was renamed to last.crashed.'"
  exit 0
fi

mkdir -p "$(dirname "$marker")"
touch "$marker"
# Fully detach this job so run-shell doesn't wait for it. TMUX is inherited, so
# has-session checks this server. It fails if the server has died, and then
# the marker stays in place.
(
  sleep "$grace_seconds"
  tmux has-session 2>/dev/null && rm -f "$marker"
) </dev/null >/dev/null 2>&1 &
exit 0
