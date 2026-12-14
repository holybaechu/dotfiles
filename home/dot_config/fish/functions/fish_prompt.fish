# Runs once, when fish autoloads this file.
set -g __fish_git_prompt_showdirtystate 1
set -g __fish_git_prompt_showcolorhints 1
set -g __fish_git_prompt_color_branch magenta
set -g __fish_git_prompt_color_dirtystate red
set -g __fish_git_prompt_color_stagedstate green

function fish_prompt
    set -l last_status $status

    set_color blue
    printf '%s' (prompt_pwd)
    set_color normal
    fish_git_prompt ' %s'

    if test $CMD_DURATION -gt 3000
        set -l secs (math --scale=0 $CMD_DURATION / 1000)
        set_color yellow
        if test $secs -ge 60
            printf ' %dm%ds' (math --scale=0 $secs / 60) (math $secs % 60)
        else
            printf ' %ds' $secs
        end
    end

    if test $last_status -ne 0
        set_color red
        printf ' [%s]' (fish_status_to_signal $last_status)
    end

    set_color normal
    printf '\n❯ '
end
