# browser-use only loads agent_helpers.py, and agents add their own helpers
# to it, so chezmoi only makes sure it loads the 1Password ones.
import sys

MARKER = "# 1Password helpers, kept here by chezmoi."
current = sys.stdin.read()
if MARKER not in current:
    hook = (
        f"{MARKER}\n"
        "import os as _os, sys as _sys; _sys.path.insert(0, _os.path.dirname(__file__))\n"
        "from onepassword_helpers import *\n"
    )
    current = hook + (f"\n{current}" if current else "")
sys.stdout.write(current)
