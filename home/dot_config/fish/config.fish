set -g fish_greeting

# Outside is-interactive: niri-session imports this login shell's PATH
# into the session, so the ~/.local/bin/wine wrapper wins in launchers too.
fish_add_path -g ~/.local/bin

if status is-interactive
    alias grep='grep --color=auto'
    mise activate fish | source

    abbr -a g git
    abbr -a gs git status -sb
    abbr -a ga git add
    abbr -a gc git commit
    abbr -a gca git commit --amend
    abbr -a gd git diff
    abbr -a gds git diff --staged
    abbr -a gp git push
    abbr -a gpf git push --force-with-lease
    abbr -a gl git pull
    abbr -a glo git lg
    abbr -a gsw git switch
    abbr -a gswc git switch -c
    abbr -a lg lazygit
    abbr -a v nvim
    abbr -a cz chezmoi
    abbr -a dc docker compose

    if type -q eza
        alias ls='eza --group-directories-first --icons=auto'
        alias ll='ls -l --git'
        alias la='ll -a'
        alias lt='ls --tree --level=2'
    end

    if type -q bat
        alias cat='bat --paging=never --style=plain'
        set -gx MANPAGER 'bat -plman'
    end

    if type -q zoxide
        zoxide init fish | source
    end

    if type -q fzf
        # fd honors .gitignore, which fzf's own walker doesn't.
        if type -q fd
            set -gx FZF_DEFAULT_COMMAND 'fd --type f --hidden --exclude .git'
            set -gx FZF_CTRL_T_COMMAND $FZF_DEFAULT_COMMAND
            set -gx FZF_ALT_C_COMMAND 'fd --type d --hidden --exclude .git'
        end
        # ANSI names only, so Ghostty's Modus palette paints them and they
        # follow the light/dark switch. Base scheme 16 puts the current
        # line on black, a solid bar on Modus Operandi.
        set -gx FZF_DEFAULT_OPTS '--height=40% --layout=reverse --border=rounded --color=16,fg+:-1:bold,bg+:-1,gutter:-1,hl:blue,hl+:blue:bold,pointer:magenta,marker:green,prompt:blue,info:yellow,border:bright-black'
        type -q bat; and set -gx FZF_CTRL_T_OPTS "--preview 'bat --color=always --line-range=:500 {}'"
        type -q eza; and set -gx FZF_ALT_C_OPTS "--preview 'eza --tree --level=2 --color=always --icons=always {}'"
        fzf --fish | source
    end
end
