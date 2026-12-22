status is-interactive; or return

set -gx SH_FOOT "$HOME/sh_foot"
set -gx PATH "$HOME/MySoftWare/jadx/bin" "$HOME/.local/bin" $PATH
set -gx CLOUD "$HOME/Documents/GoogleDrive"
set -gx ANDROID_NDK_HOME /usr/lib/android-ndk
set -gx TMPDIR /tmp
set -gx LS_COLORS "rs=0:di=38;5;33:ln=38;5;205:mh=00:pi=40;38;5;226:so=38;5;13:do=38;5;5:bd=40;38;5;226:cd=40;38;5;226:or=40;38;5;221:mi=00:su=38;5;1:sg=38;5;16:ca=38;5;9:tw=40;38;5;222:ow=38;5;34:st=40;38;5;13:ex=38;5;196:"

source "$SH_FOOT/config_file/shell/xx.interactive.fish"
alias ls='ls --color=auto -F'
alias apt='sudo apt'
alias cat='batcat -p'
alias ida='wine $HOME/MySoftWare/IDA_Pro_7.7/ida64.exe'

# 进入 $CLOUD 目录（含子目录）立即异步触发 Google Drive 双向同步
function _cloud_auto_sync --on-variable PWD
    if set -q CLOUD; and test -n "$CLOUD"; and test -x "$HOME/.local/bin/gdrive-bisync.sh"
        if test "$PWD" = "$CLOUD"; or string match -q "$CLOUD/*" -- "$PWD"
            "$HOME/.local/bin/gdrive-bisync.sh" --trigger >/dev/null 2>&1 &
            disown 2>/dev/null
        end
    end
end
_cloud_auto_sync
