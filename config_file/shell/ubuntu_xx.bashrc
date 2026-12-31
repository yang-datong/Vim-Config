[[ $- == *i* ]] || return

export N_PREFIX="$HOME/.local"
export PATH="$HOME/.local/bin:$PATH"
export PATH="$HOME/MySoftWare/jadx/bin:$PATH"
export PATH="$HOME/.npm-global/bin:$PATH"

export SH_FOOT=$HOME/sh_foot
export CLOUD=$HOME/Documents/GoogleDrive
export ANDROID_NDK_HOME=/usr/lib/android-ndk
export TMPDIR=/tmp
export LS_COLORS="rs=0:di=38;5;33:ln=38;5;205:mh=00:pi=40;38;5;226:so=38;5;13:do=38;5;5:bd=40;38;5;226:cd=40;38;5;226:or=40;38;5;221:mi=00:su=38;5;1:sg=38;5;16:ca=38;5;9:tw=40;38;5;222:ow=38;5;34:st=40;38;5;13:ex=38;5;196:"

source "$SH_FOOT/config_file/shell/xx.interactive.bash"
alias ls='ls --color=auto -F'
alias apt='sudo apt'
alias cat='batcat -p'
alias ida='wine $HOME/MySoftWare/IDA_Pro_7.7/ida64.exe'

# 进入 $CLOUD 目录（含子目录）立即异步触发 Google Drive 双向同步
_cloud_last_pwd=""
_cloud_auto_sync() {
	if [ "$PWD" != "$_cloud_last_pwd" ]; then
		_cloud_last_pwd="$PWD"
		if [ -n "${CLOUD:-}" ] && { [ "$PWD" = "$CLOUD" ] || [[ "$PWD" == "$CLOUD/"* ]]; } && [ -x "$HOME/.local/bin/gdrive-bisync.sh" ]; then
			("$HOME/.local/bin/gdrive-bisync.sh" --trigger >/dev/null 2>&1 &)
		fi
	fi
}
case $PROMPT_COMMAND in
    *_cloud_auto_sync*) ;;
    *) PROMPT_COMMAND="_cloud_auto_sync; $PROMPT_COMMAND" ;;
esac
