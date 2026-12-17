"""Turns Surfingkeys off in the tabs browser-use drives.

Surfingkeys reads keys the agent sends as its own commands, and blurs the
inputs the agent focuses from JS (enableAutoFocus is off). Its settings run
in each new document and ask, through a DOM event, whether this tab is an
agent's. The script added here answers yes, from the page's main world,
before any extension script runs. It lives on the agent's CDP session, so
a tab given back to the person answers no again from its next page on.
"""
from browser_harness import helpers as _bh

__all__ = ["goto_url", "switch_tab"]

# Kept in step with the agent-tab check in ~/.config/surfingkeys/config.js.
_ANSWER_AGENT_TAB = (
    "if(!window.__browserUseAgentTab){window.__browserUseAgentTab=1;"
    "addEventListener('browser-use:agent-tab',e=>e.preventDefault())}"
)

_goto_url, _switch_tab = _bh.goto_url, _bh.switch_tab


def _mark_agent_tab(session_id=None):
    _bh.cdp("Page.addScriptToEvaluateOnNewDocument", session_id=session_id,
            source=_ANSWER_AGENT_TAB, runImmediately=True)


def goto_url(url):
    # new_tab(url) navigates through this too.
    _mark_agent_tab()
    return _goto_url(url)


def switch_tab(target, activate=False):
    session_id = _switch_tab(target, activate)
    _mark_agent_tab(session_id)
    return session_id
