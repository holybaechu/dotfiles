"""1Password logins for browser-use, through the 1Password CLI.

The secret goes from `op` straight into the page. These helpers never print
or return it, and the recorder only sees the op_* call, so passwords and
one-time codes stay out of the agent's output and of session recordings.
"""
import json
import subprocess
from urllib.parse import urlparse

from browser_harness import helpers as _bh

__all__ = ["op_logins", "op_fill", "op_fill_otp"]


def _op(*args):
    result = subprocess.run(["op", *args], capture_output=True, text=True)
    if result.returncode != 0:
        raise RuntimeError(f"op {args[0]} {args[1]}: {result.stderr.strip()}")
    return result.stdout


def _host(url):
    host = urlparse(url if "//" in url else f"//{url}").hostname or ""
    return host.removeprefix("www.")


def op_logins(url=None):
    """Logins whose website matches the URL's domain (default: the current tab's),
    as [{id, title, vault, username, urls}]. No passwords."""
    host = _host(url or _bh.page_info()["url"])
    matches = []
    for item in json.loads(_op("item", "list", "--categories", "Login", "--format", "json")):
        urls = [u.get("href", "") for u in item.get("urls", [])]
        hosts = [_host(u) for u in urls]
        if any(h and (host == h or host.endswith(f".{h}") or h.endswith(f".{host}")) for h in hosts):
            matches.append({
                "id": item["id"],
                "title": item["title"],
                "vault": item["vault"]["name"],
                "username": item.get("additional_information", ""),
                "urls": urls,
            })
    return matches


def op_fill(selector, item, field="password", vault=None, timeout=0.0):
    """Type a login's field (password, username, ...) into the input at selector.
    item is an id or title from op_logins()."""
    args = ["item", "get", item, "--fields", f"label={field}", "--reveal", "--format", "json"]
    if vault:
        args += ["--vault", vault]
    _bh.fill_input(selector, json.loads(_op(*args))["value"], timeout=timeout)


def op_fill_otp(selector, item, vault=None, timeout=0.0):
    """Type a login's current one-time code into the input at selector."""
    args = ["item", "get", item, "--otp"]
    if vault:
        args += ["--vault", vault]
    _bh.fill_input(selector, _op(*args).strip(), timeout=timeout)
