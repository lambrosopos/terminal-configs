#!/usr/bin/env bash
# Patches tmux plugins that break under proot, where /dev/fd isn't per-process,
# so bash process substitution `<(...)` fails ("/dev/fd/63: No such file").
#
# tmux-resurrect's restore.sh reads each saved pane with `done < <(echo "$pane")`.
# Under proot that read fails, so no panes get restored. The script then thinks
# session 0 wasn't restored and kills it. That is the only session, so the
# server exits on every auto-restore.
#
# This runs from .tmux.conf before TPM loads the plugins. It does nothing where
# process substitution works, so plugin checkouts elsewhere stay unmodified
# (TPM updates them with `git pull`).

bash -c 'cat <(true)' >/dev/null 2>&1 && exit 0

plugins="${TMUX_PLUGIN_MANAGER_PATH:-$HOME/.tmux/plugins}"
restore="${plugins%/}/tmux-resurrect/scripts/restore.sh"

if [ -f "$restore" ] && grep -qF 'done < <(echo "$pane")' "$restore"; then
  sed -i 's|done < <(echo "$pane")|done <<< "$pane"|' "$restore"
fi
exit 0
