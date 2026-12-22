# Ubuntu / macOS 交互式 Fish 共用配置
set -g fish_greeting
if test -r "$HOME/.AI-Key.txt"
    while read -l key value rest
        switch "$key"
            case GEMINI_API_KEY OPENAI_API_KEY DEEPSEEK_API_KEY ANTHROPIC_AUTH_TOKEN
                set -gx $key "$value"
        end
    end < "$HOME/.AI-Key.txt"
    set -gx AVANTE_GEMINI_API_KEY "$GEMINI_API_KEY"
    set -gx AVANTE_OPENAI_API_KEY "$OPENAI_API_KEY"
end

test -r "$HOME/.tmp_aliases.sh"; and source "$HOME/.tmp_aliases.sh"
test -r "$HOME/.common_aliases.sh"; and source "$HOME/.common_aliases.sh"
type -q set-proxy; and set-proxy
test -r "$HOME/.autojump/share/autojump/autojump.fish"; and source "$HOME/.autojump/share/autojump/autojump.fish"

function restore_cursor_shape --on-event fish_prompt
    isatty stdout; and test "$TERM" != dumb; or return 0
    if test -n "$TMUX"
        printf '\033Ptmux;\033\033[6 q\033\\'
    else
        printf '\033[6 q'
    end
end
