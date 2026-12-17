// Surfingkeys reads this through "Load settings from" on its settings page,
// which needs "Allow access to file URLs" on the extension.

// Off in the tabs browser-use drives, where it would take the agent's keys
// as commands and blur the inputs it focuses. Those tabs cancel this event
// (agent_tab_helpers.py in browser-use's agent workspace).
if (!window.dispatchEvent(new CustomEvent("browser-use:agent-tab", { cancelable: true }))) {
  settings.blocklistPattern = /.*/;
}

// Pages can't grab focus into a text box when it appears either, not only
// on load; keys keep working.
settings.enableAutoFocus = false;

// Type the alias and a space in the omnibar. skipMaps keeps them out of the
// s<alias> mappings, where gh would shadow the built-in sg.
const searchAliases = [
  ["gh", "GitHub", "https://github.com/search?type=code&q="],
  ["mdn", "MDN", "https://developer.mozilla.org/en-US/search?q="],
  ["aw", "ArchWiki", "https://wiki.archlinux.org/index.php?search="],
  ["aur", "AUR", "https://aur.archlinux.org/packages?K="],
];
for (const [alias, prompt, url] of searchAliases) {
  api.addSearchAlias(alias, prompt, url, "s", null, null, "o", { skipMaps: true });
}

settings.theme = `
.sk_theme {
  background: #1e1e1e;
  color: #d4d4d4;
}
.sk_theme input {
  color: #d4d4d4;
}
.sk_theme .url {
  color: #8ab4f8;
}
.sk_theme .annotation {
  color: #9aa0a6;
}
.sk_theme .omnibar_highlight {
  color: #fdd663;
}
.sk_theme #sk_omnibarSearchResult ul li:nth-child(odd) {
  background: #252525;
}
.sk_theme #sk_omnibarSearchResult ul li.focused {
  background: #3c3c3c;
}
`;
