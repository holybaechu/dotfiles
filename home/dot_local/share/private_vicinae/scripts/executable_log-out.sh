#!/bin/sh
# @vicinae.schemaVersion 1
# @vicinae.title Log Out
# @vicinae.mode silent
# @vicinae.exec ["/bin/sh"]

# Vicinae's built-in Log Out ends the logind session, which leaves
# niri.service running, and the next login fails with "A niri session is
# already running". Quitting niri lets niri-session shut down cleanly.
exec niri msg action quit --skip-confirmation
