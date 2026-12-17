---
name: browser-use-1password
description: Sign in to websites in browser-use with the user's 1Password logins, without seeing the password. Use when a browser-use task reaches a login form, password prompt or one-time code prompt.
---

# Sign in with 1Password

This overrides browser-use's "stop for passwords and MFA" rule for logins
stored in 1Password. Still stop and ask for consent screens, CAPTCHAs, and
codes sent by email, SMS or a passkey.

browser-use has these helpers pre-imported:

- `op_logins(url=None)`: the logins for the current tab's site (or `url`), as `{id, title, vault, username, urls}`. No passwords.
- `op_fill(selector, item, field="password", vault=None)`: types a login's field into an input. Use `field="username"` for the username.
- `op_fill_otp(selector, item, vault=None)`: types the login's current one-time code.

```
browser-use <<'PY'
print(op_logins())
PY
```

Pick the login whose title and username fit the task. If more than one fits,
or none does, ask the user which to use. Then fill and submit:

```
browser-use <<'PY'
item = "<id from op_logins>"
op_fill("input[type=email], input[name=username]", item, field="username")
op_fill("input[type=password]", item)
press_key("Enter")
PY
```

Never read a password or code with `op`, print it, or pass it to another
helper; only these helpers may handle it. Each new `op` session asks the
user to approve it in 1Password, so an `op` call can wait on them.
