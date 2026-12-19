#!/bin/bash
# v. 20261219.160200 - start feeds, then a login shell on a fresh pty so bash keeps job control

# 2026.12.19 - v. 0.1 - initial release
#
# screen-podsync.sh
#
# Screen window helper for yt2podcast2. Runs feeds-start as podsync, then leaves
# an interactive login shell that owns the window TTY.
#

feeds_start=/home/podsync/bin/feeds-start.sh

if [[ -x "$feeds_start" ]]; then
  /bin/su - podsync -c "$feeds_start" || true
else
  echo "WARNING: ${feeds_start} is missing or not executable" >&2
fi

# `su -c '...; exec bash -l'` leaves an interactive bash that is not the TTY
# foreground group. script(1) allocates a new pty so the leftover login shell
# can enable job control.
if [[ -x /usr/bin/script ]]; then
  exec /usr/bin/script -q -c "/bin/su - podsync" /dev/null
fi

exec /bin/su - podsync
