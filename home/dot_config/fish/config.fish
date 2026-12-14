set -g fish_greeting

if status is-interactive
    alias grep='grep --color=auto'
    mise activate fish | source
end
