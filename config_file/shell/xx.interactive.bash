# Ubuntu / macOS 交互式 Bash 共用配置（兼容 Bash 3.2）
PS1='\[\033[1;37m\]\$ \[\033[0m\]'
export HISTCONTROL=ignoredups:erasedups
export HISTSIZE=500000 HISTFILESIZE=500000
shopt -s histappend checkwinsize

_restore_cursor_shape() {
    [[ -t 1 && ${TERM:-} != dumb ]] || return 0
    if [[ -n ${TMUX:-} ]]; then
        printf '\033Ptmux;\033\033[6 q\033\\'
    else
        printf '\033[6 q'
    fi
}
# 及时写入历史，不在每次提示时重新加载其他终端的命令。
case ${PROMPT_COMMAND:-} in
    *_restore_cursor_shape*) ;;
    *) PROMPT_COMMAND="history -a; _restore_cursor_shape${PROMPT_COMMAND:+; $PROMPT_COMMAND}" ;;
esac

if [[ -r "$HOME/.AI-Key.txt" ]]; then
    while read -r _key _value _rest || [[ -n $_key ]]; do
        case $_key in
            GEMINI_API_KEY|OPENAI_API_KEY|DEEPSEEK_API_KEY|ANTHROPIC_AUTH_TOKEN)
                export "$_key=$_value" ;;
        esac
    done < "$HOME/.AI-Key.txt"
    unset _key _value _rest
fi

[[ -r "$HOME/.tmp_aliases.sh" ]] && source "$HOME/.tmp_aliases.sh"
[[ -r "$HOME/.common_aliases.sh" ]] && source "$HOME/.common_aliases.sh"
if type set-proxy >/dev/null 2>&1; then
    set-proxy
fi
if [[ -r "$HOME/.autojump/share/autojump/autojump.bash" ]]; then
    source "$HOME/.autojump/share/autojump/autojump.bash"
fi
