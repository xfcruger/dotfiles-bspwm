if test -f /usr/share/cachyos-fish-config/conf.d/done.fish
    source /usr/share/cachyos-fish-config/conf.d/done.fish
end

if test -f /usr/share/cachyos-fish-config/conf.d/colors.fish
    source /usr/share/cachyos-fish-config/conf.d/colors.fish
end

function fish_greeting
    fastfetch --config ~/.config/fastfetch/fastfetch.jsonc
end

set -gx MANROFFOPT "-c"
set -gx MANPAGER "sh -c 'col -bx | bat -l man -p'"

set -g __done_min_cmd_duration 10000
set -g __done_notification_urgency_level low

if test -f ~/.fish_profile
    source ~/.fish_profile
end

for dir in ~/.local/bin ~/.cargo/bin
    if test -d $dir
        fish_add_path -g $dir
    end
end

set -g fish_color_normal f7d6c8
set -g fish_color_command f44d0f --bold
set -g fish_color_keyword f44d0f
set -g fish_color_quote f7d6c8
set -g fish_color_redirection ab1c0a
set -g fish_color_end ab1c0a
set -g fish_color_error ff2a1a --bold
set -g fish_color_param f7d6c8
set -g fish_color_valid_path --underline
set -g fish_color_option f7d6c8
set -g fish_color_comment 8a5a4d
set -g fish_color_operator f44d0f
set -g fish_color_escape f44d0f
set -g fish_color_autosuggestion 6e4236
set -g fish_color_cwd f44d0f --bold
set -g fish_color_user f7d6c8
set -g fish_color_host ab1c0a
set -g fish_color_cancel -r
set -g fish_pager_color_progress f7d6c8 --background=ab1c0a
set -g fish_pager_color_prefix f44d0f --bold --underline
set -g fish_pager_color_completion f7d6c8
set -g fish_pager_color_description 8a5a4d

function __history_previous_command
    switch (commandline -t)
        case "!"
            commandline -t $history[1]; commandline -f repaint
        case "*"
            commandline -i !
    end
end

function __history_previous_command_arguments
    switch (commandline -t)
        case "!"
            commandline -t ""
            commandline -f history-token-search-backward
        case "*"
            commandline -i '$'
    end
end

if test "$fish_key_bindings" = "fish_vi_key_bindings"
    bind -Minsert ! __history_previous_command
    bind -Minsert '$' __history_previous_command_arguments
else
    bind ! __history_previous_command
    bind '$' __history_previous_command_arguments
end

function history
    builtin history --show-time='%F %T ' $argv
end

function backup --argument filename
    cp -v $filename $filename.bak
end

function copy
    set count (count $argv | tr -d \n)
    if test "$count" = 2; and test -d "$argv[1]"
        set from (echo $argv[1] | trim-right /)
        set to (echo $argv[2])
        command cp -r $from $to
    else
        command cp $argv
    end
end

alias ls='eza -al --color=always --group-directories-first --icons=always'
alias la='eza -a --color=always --group-directories-first --icons=always'
alias ll='eza -l --color=always --group-directories-first --icons=always'
alias lt='eza -aT --color=always --group-directories-first --icons=always'
alias l.="eza -a | grep -e '^\.'"
alias grubup="sudo grub-mkconfig -o /boot/grub/grub.cfg"
alias fixpacman="sudo rm -f /var/lib/pacman/db.lck"
alias tarnow='tar -acf '
alias untar='tar -zxvf '
alias wget='wget -c '
alias psmem='ps auxf | sort -nr -k 4'
alias psmem10='ps auxf | sort -nr -k 4 | head -10'
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'
alias .....='cd ../../../..'
alias ......='cd ../../../../..'
alias dir='dir --color=auto'
alias vdir='vdir --color=auto'
alias grep='grep --color=auto'
alias fgrep='fgrep --color=auto'
alias egrep='egrep --color=auto'
alias hw='hwinfo --short'
alias big="expac -H M '%m\t%n' | sort -h | nl"
alias gitpkg='pacman -Q | grep -i "\-git" | wc -l'
alias update='sudo cachyos-rate-mirrors && sudo pacman -Syu'
alias mirror="sudo cachyos-rate-mirrors"
alias cleanup='sudo pacman -Rns (pacman -Qtdq)'
alias jctl="journalctl -p 3 -xb"
alias rip="expac --timefmt='%Y-%m-%d %T' '%l\t%n %v' | sort | tail -200 | nl"
