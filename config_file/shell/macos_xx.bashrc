[[ $- == *i* ]] || return

export PATH=/Applications/Inkscape.app/Contents/MacOS:$PATH
for _py_bin in "$HOME"/Library/Python/*/bin; do
  [[ -d "$_py_bin" ]] || continue
  export PATH="$_py_bin:$PATH"
done
unset _py_bin
export PATH=$HOME/.cargo/bin:$HOME/.local/bin:$PATH

export SH_FOOT=$HOME/sh_foot
export CLOUD=$HOME/Library/Mobile\ Documents/com~apple~CloudDocs
if [[ "$(uname -m)" == "arm64" ]]; then
  export ANDROID_NDK_HOME="/opt/homebrew/share/android-ndk"
  [[ ":$PATH:" != *":/opt/homebrew/bin:"* ]] && export PATH="/opt/homebrew/bin:$PATH"
else
  [[ -d "/usr/local/opt/node/bin" ]] && export PATH="/usr/local/opt/node/bin:$PATH"
  export ANDROID_NDK_HOME="$HOME/Library/Android/Sdk/ndk"
fi
# Homebrew 清华镜像源与优化配置
export HOMEBREW_API_DOMAIN="https://mirrors.tuna.tsinghua.edu.cn/homebrew-bottles/api"
export HOMEBREW_BOTTLE_DOMAIN="https://mirrors.tuna.tsinghua.edu.cn/homebrew-bottles"
export HOMEBREW_NO_AUTO_UPDATE=1
export no_proxy="localhost,127.0.0.1,mirrors.tuna.tsinghua.edu.cn,mirrors.ustc.edu.cn${no_proxy:+,${no_proxy}}"
export LSCOLORS="exfxcxdxbxegedabagacad"

source "$SH_FOOT/config_file/shell/xx.interactive.bash"
alias ls='ls -GF'
alias cat='bat -p'
alias gdb='lldb'
alias ldd='otool -L'
alias ida='/Applications/IDA\ Professional\ 9.0.app/Contents/MacOS/ida'
alias lscpu='sysctl -a | grep machdep.cpu'
