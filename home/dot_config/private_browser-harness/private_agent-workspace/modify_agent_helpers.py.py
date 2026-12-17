# browser-use only loads agent_helpers.py, and agents add their own helpers
# to it, so chezmoi only keeps a block at its top that loads its own modules.
import re
import sys

MODULES = ["onepassword_helpers", "agent_tab_helpers"]
HOOK = (
    "# Helpers, kept here by chezmoi.\n"
    "import os as _os, sys as _sys; _sys.path.insert(0, _os.path.dirname(__file__))\n"
    + "".join(f"from {m} import *\n" for m in MODULES)
)
# This block, or the older one that only loaded the 1Password helpers.
OLD_HOOK = re.compile(
    r"\A# (?:Helpers|1Password helpers), kept here by chezmoi\.\n"
    r"import os as _os, sys as _sys;.*\n"
    r"(?:from \w+ import \*\n)*\n?"
)

current = OLD_HOOK.sub("", sys.stdin.read())
sys.stdout.write(HOOK + (f"\n{current}" if current else ""))
