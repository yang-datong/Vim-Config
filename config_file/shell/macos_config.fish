status is-interactive; or return

set -gx SH_FOOT "$HOME/sh_foot"
set -gx PATH /Applications/Inkscape.app/Contents/MacOS $PATH
for py_bin in "$HOME"/Library/Python/*/bin
    test -d "$py_bin"; and set -gx PATH "$py_bin" $PATH
end
set -gx PATH "$HOME/.cargo/bin" "$HOME/.local/bin" $PATH
set -gx CLOUD "$HOME/Library/Mobile Documents/com~apple~CloudDocs"
if test (uname -m) = arm64
    set -gx ANDROID_NDK_HOME /opt/homebrew/share/android-ndk
    contains -- /opt/homebrew/bin $PATH; or set -gx PATH /opt/homebrew/bin $PATH
else
    test -d /usr/local/opt/node/bin; and set -gx PATH /usr/local/opt/node/bin $PATH
    set -gx ANDROID_NDK_HOME "$HOME/Library/Android/Sdk/ndk"
end
set -gx HOMEBREW_API_DOMAIN https://mirrors.tuna.tsinghua.edu.cn/homebrew-bottles/api
set -gx HOMEBREW_BOTTLE_DOMAIN https://mirrors.tuna.tsinghua.edu.cn/homebrew-bottles
set -gx HOMEBREW_NO_AUTO_UPDATE 1
set -gx no_proxy (string join , localhost 127.0.0.1 mirrors.tuna.tsinghua.edu.cn mirrors.ustc.edu.cn $no_proxy)
set -gx LSCOLORS "exfxcxdxbxegedabagacad"

source "$SH_FOOT/config_file/shell/xx.interactive.fish"
alias ls='ls -GF'
alias cat='bat -p'
alias gdb='lldb'
alias ldd='otool -L'
alias ida='/Applications/IDA\ Professional\ 9.0.app/Contents/MacOS/ida'
alias lscpu='sysctl -a | grep machdep.cpu'
