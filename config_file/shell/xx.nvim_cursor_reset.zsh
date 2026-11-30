[[ -n "${XX_NVIM_CURSOR_RESET_LOADED-}" ]] && return
typeset -g XX_NVIM_CURSOR_RESET_LOADED=1

autoload -Uz add-zsh-hook

# Always restore terminal cursor to steady bar before each prompt so editors
# launched indirectly (e.g., `git difftool`, `git commit`) also reset cleanly.
reset_cursor_after_nvim_precmd() {
  [[ -t 1 && "${TERM-}" != "dumb" ]] || return 0

  local seq=$'\e[6 q'
  if [[ -n "${TMUX-}" ]]; then
    seq=$'\ePtmux;\e\e[6 q\e\\'
  fi
  print -n -- "$seq"
}

add-zsh-hook -d preexec mark_nvim_cursor_reset_preexec 2>/dev/null
add-zsh-hook precmd reset_cursor_after_nvim_precmd
