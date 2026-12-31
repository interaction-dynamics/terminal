# Zeph shell integration for zsh. Loaded because the app starts zsh with
# ZDOTDIR pointing at this folder. It puts the user's ZDOTDIR back, sources
# their .zshenv, then adds two hooks so the app knows the shell's state:
#
#   precmd  -> OSC 133;D;<exit> (command finished) and OSC 7 (folder),
#              which also tells the app a prompt is ready
#   preexec -> OSC 133;C (command started)
#   prompt  -> OSC 133;A / 133;B around the shell's own prompt (smart input
#              off), so a resize redraws it instead of duplicating it
#
# With ZEPH_SMART_INPUT=1 the shell's own prompt is emptied: the app draws
# its own prompt line and input box. The terminal cursor is hidden at the
# prompt, and the folder header is drawn when a command is accepted, right
# above it. Nothing changes outside this terminal.
#
# `ssh` announces a terminal type remote hosts know (see the function below).

if [[ -n "${ZEPH_ZSH_ZDOTDIR+X}" ]]; then
    builtin export ZDOTDIR="$ZEPH_ZSH_ZDOTDIR"
    builtin unset ZEPH_ZSH_ZDOTDIR
else
    builtin unset ZDOTDIR
fi

{
    builtin typeset _zeph_file=${ZDOTDIR-$HOME}"/.zshenv"
    [[ ! -r "$_zeph_file" ]] || builtin source -- "$_zeph_file"
} always {
    builtin unset _zeph_file
    if [[ -o interactive ]]; then
        builtin typeset -g _zeph_running=0
        builtin typeset -g _zeph_first=1

        # Warp-style blocks (smart input only): a dim header with the folder
        # and git branch above each command, and a thin line after its output
        # with the exit status and duration. libghostty draws the output, so
        # the shell prints these lines itself.
        builtin zmodload -F zsh/datetime p:EPOCHREALTIME 2>/dev/null
        builtin typeset -g _zeph_started=''

        # Current git branch without starting a process (reads .git/HEAD).
        _zeph_branch() {
            REPLY=''
            builtin local dir=$PWD head='' gitdir
            while true; do
                if [[ -f $dir/.git/HEAD ]]; then
                    head=$(<$dir/.git/HEAD); break
                elif [[ -f $dir/.git ]]; then
                    gitdir=$(<$dir/.git); gitdir=${gitdir#gitdir: }
                    [[ $gitdir == /* ]] || gitdir=$dir/$gitdir
                    [[ -f $gitdir/HEAD ]] && head=$(<$gitdir/HEAD)
                    break
                fi
                [[ $dir == / || -z $dir ]] && break
                dir=${dir:h}
            done
            if [[ $head == 'ref: refs/heads/'* ]]; then REPLY=${head#ref: refs/heads/}
            elif [[ -n $head ]]; then REPLY=${head[1,7]}; fi
        }

        # Thin line closing the block, with ✗ status and duration on the right.
        _zeph_block_end() {
            builtin local exit_status=$1 info='' plain='' ms line=''
            if [[ -n $_zeph_started && -n $EPOCHREALTIME ]]; then
                ms=$(( (EPOCHREALTIME - _zeph_started) * 1000 ))
                if (( ms < 1000 )); then info=$(builtin printf '%.3fs' $(( ms / 1000.0 )))
                elif (( ms < 60000 )); then info=$(builtin printf '%.1fs' $(( ms / 1000.0 )))
                else info="$(( ${ms%.*} / 60000 ))m $(( ${ms%.*} % 60000 / 1000 ))s"; fi
            fi
            plain=" $info"
            if (( exit_status != 0 )); then plain=" ✗ $exit_status$plain"; fi
            builtin local n=$(( ${COLUMNS:-80} - ${#plain} - 1 ))
            (( n < 4 )) && n=4
            repeat $n line+='─'
            if (( exit_status != 0 )); then
                builtin printf '\e[2m%s\e[0m \e[31m✗ %s\e[0m\e[2m %s\e[0m\n' "$line" "$exit_status" "$info"
            else
                builtin printf '\e[2m%s %s\e[0m\n' "$line" "$info"
            fi
        }

        # Dim header above a command (folder and branch), as prompt text in REPLY.
        _zeph_block_header() {
            _zeph_branch
            builtin local where=${(%):-%~}
            [[ -n $REPLY ]] && where+=" git:($REPLY)"
            REPLY="%{"$'\e[2m'"%}${where//\%/%%}%{"$'\e[0m'"%}"
        }

        # While waiting, the prompt is empty and the cursor hidden: the app's
        # input box is the prompt. On Enter, the header is drawn in place of the
        # empty prompt, so it sits right above the command in the scrollback.
        _zeph_accept_line() {
            if [[ "$ZEPH_SMART_INPUT" == 1 && -n ${BUFFER//[[:space:]]/} ]]; then
                _zeph_block_header
                PROMPT=$REPLY$'\n'
                zle reset-prompt
                PROMPT=''
            fi
            zle _zeph_orig_accept_line
        }

        # Prompt marks (smart input off): OSC 133;A where the shell's prompt
        # starts, OSC 133;B where the typed command starts. On a resize,
        # libghostty erases a marked prompt before reflowing and lets zsh draw
        # it again; unmarked, the reflowed old prompt stays on screen and the
        # redrawn one lands next to it. A new tab always resizes once (its
        # shell starts before the view has its real size).
        # Marks inside PS1 are written again on every redraw; when another
        # precmd hook still runs after ours (first prompt), it could replace
        # PS1, so the start mark is printed directly instead.
        _zeph_mark_prompt() {
            builtin local last=$1
            if (( ! last )) || [[ ! -o prompt_percent ]]; then
                builtin zle || builtin printf '\e]133;A\a'
                return
            fi
            # Start again from the unmarked prompt unless a theme changed it.
            if [[ -n ${_zeph_plain_ps1+X} && $PS1 == "$_zeph_marked_ps1" ]]; then
                PS1=$_zeph_plain_ps1
            fi
            _zeph_plain_ps1=$PS1
            # A trailing lone % would eat the { of the end mark.
            [[ $PS1 == *[^%]% || $PS1 == % ]] && PS1+=%
            PS1=$'%{\e]133;A\a%}'$PS1$'%{\e]133;B\a%}'
            _zeph_marked_ps1=$PS1
        }

        _zeph_precmd() {
            builtin local exit_status=$? ran=$_zeph_running
            builtin local last=0
            [[ ${precmd_functions[-1]} == _zeph_precmd ]] && last=1
            if (( _zeph_running )); then
                builtin printf '\e]133;D;%s\a' "$exit_status"
                _zeph_running=0
            fi
            # localhost: libghostty only accepts a local host, and macOS changes
            # the machine's hostname with the network.
            builtin printf '\e]7;kitty-shell-cwd://localhost%s\a' "${PWD}"

            if (( _zeph_first )); then
                _zeph_first=0
                # Run after every other precmd hook (themes set PROMPT in theirs).
                precmd_functions=(${precmd_functions:#_zeph_precmd} _zeph_precmd)
                # Wrap accept-line after .zshrc, keeping any plugin's own wrapper.
                if [[ "$ZEPH_SMART_INPUT" == 1 ]]; then
                    zle -A accept-line _zeph_orig_accept_line
                    zle -N accept-line _zeph_accept_line
                fi
            fi
            if [[ "$ZEPH_SMART_INPUT" == 1 ]]; then
                PROMPT='' RPROMPT='' PS2=''
                (( ran )) && _zeph_block_end $exit_status
                builtin printf '\e[?25l'
            else
                _zeph_mark_prompt $last
            fi
        }

        _zeph_preexec() {
            # Other preexec hooks and the command see the unmarked prompt.
            if [[ -n ${_zeph_plain_ps1+X} && $PS1 == "$_zeph_marked_ps1" ]]; then
                PS1=$_zeph_plain_ps1
            fi
            _zeph_running=1
            _zeph_started=$EPOCHREALTIME
            # The program gets the terminal: show the cursor again.
            [[ "$ZEPH_SMART_INPUT" == 1 ]] && builtin printf '\e[?25h'
            builtin printf '\e]133;C\a'
        }

        # Remote hosts rarely have the terminfo entry of our TERM
        # (xterm-ghostty): clear, vim, less… fail there with "unknown terminal
        # type". ssh passes TERM on, so give it one every host knows. Only ssh
        # sees the change; a TERM the user chose is left alone. Defined before
        # .zshrc, so an ssh alias still works and an ssh function replaces it.
        function ssh {
            if [[ $TERM == xterm-ghostty ]]; then
                TERM=xterm-256color builtin command ssh "$@"
            else
                builtin command ssh "$@"
            fi
        }

        builtin autoload -Uz add-zsh-hook
        add-zsh-hook precmd _zeph_precmd
        add-zsh-hook preexec _zeph_preexec
    fi
}
