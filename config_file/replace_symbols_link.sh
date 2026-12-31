#!/bin/bash
set -e
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SH_FOOT="${SH_FOOT:-$(cd "$SCRIPT_DIR/.." && pwd)}"
ME="$HOME"
if [[ -z "$TMPDIR" ]]; then TMPDIR=/tmp; fi
TMP="$TMPDIR"

main() {
	if [ "$(uname)" == "Darwin" ]; then
		replace_symbols_link "$ME/.config/fish/config.fish" "$SH_FOOT/config_file/shell/macos_config.fish"
		replace_symbols_link "$ME/.bashrc" "$SH_FOOT/config_file/shell/macos_xx.bashrc"
		replace_symbols_link "$ME/.zshrc" "$SH_FOOT/config_file/shell/macos_xx.zshrc"
	elif [ "$(uname)" == "Linux" ]; then
		replace_symbols_link "$ME/.config/fish/config.fish" "$SH_FOOT/config_file/shell/ubuntu_config.fish"
		replace_symbols_link "$ME/.bashrc" "$SH_FOOT/config_file/shell/ubuntu_xx.bashrc"
		replace_symbols_link "$ME/.zshrc" "$SH_FOOT/config_file/shell/ubuntu_xx.zshrc"
	fi
	replace_symbols_link "$ME/.common_aliases.sh" "$SH_FOOT/config_file/shell/xx.common_aliases.sh"

	if [ -f /.dockerenv ]; then
		replace_symbols_link "$ME/.config/fish/functions/fish_prompt.fish" "$SH_FOOT/config_file/shell/fish_prompt_docker.fish"
	else
		replace_symbols_link "$ME/.config/fish/functions/fish_prompt.fish" "$SH_FOOT/config_file/shell/fish_prompt.fish"
	fi

	replace_symbols_link "$ME/.config/nvim/filetype.vim" "$SH_FOOT/config_file/nvim/filetype.vim"
	replace_symbols_link "$ME/.clang-format" "$SH_FOOT/config_file/xx.clang-format"
	replace_symbols_link "$ME/.clangd" "$SH_FOOT/config_file/xx.clangd"
	replace_symbols_link "$ME/.aria2/aria2.conf" "$SH_FOOT/config_file/aria2.conf"
	replace_symbols_link "$ME/.axelrc" "$SH_FOOT/config_file/xx.axelrc"

	replace_symbols_link "$ME/.tmux.conf" "$SH_FOOT/config_file/xx.tmux.conf"

	#vim
	replace_symbols_link "$ME/.vimrc" "$SH_FOOT/config_file/nvim/xx.vimrc"
	#neovim
	replace_symbols_link "$ME/.config/nvim/init.vim" "$SH_FOOT/config_file/nvim/init-lazy.vim" #lazy-vim
	#replace_symbols_link "$ME/.config/nvim/init.vim" "$SH_FOOT/config_file/nvim/init.vim" #vim-plug
	replace_symbols_link "$ME/.config/nvim/yj.lua" "$SH_FOOT/config_file/nvim/yj.lua"
	replace_symbols_link "$ME/.config/nvim/coc-settings.json" "$SH_FOOT/config_file/nvim/coc-settings.json"
	replace_symbols_link "$ME/.config/nvim/function.vim" "$SH_FOOT/config_file/nvim/function.vim"
	replace_symbols_link "$ME/.config/nvim/unite_extension.vim" "$SH_FOOT/config_file/nvim/unite_extension.vim"

	#android ndk
	if [ "$(uname)" == "Darwin" ] && [ -n "$ANDROID_NDK_HOME" ]; then
		replace_symbols_link "$ANDROID_NDK_HOME/simpleperf/report_html.js" "$SH_FOOT/config_file/simpleperf/report_html.js"
	fi

	#mpv
	mkdir -p "$ME/.config/mpv"
	replace_symbols_link "$ME/.config/mpv/mpv.conf" "$SH_FOOT/config_file/mpv.conf"
	replace_symbols_link "$ME/.config/mpv/scripts/space-restart.lua" "$SH_FOOT/config_file/space-restart.lua"
	replace_symbols_link "$ME/.config/mpv/shaders/FSR.glsl" "$SH_FOOT/config_file/mpv_shaders/FSR.glsl"
	replace_symbols_link "$ME/.config/mpv/shaders/RCAS_native.glsl" "$SH_FOOT/config_file/mpv_shaders/RCAS_native.glsl"
	replace_symbols_link "$ME/.config/mpv/shaders/CAS-scaled.glsl" "$SH_FOOT/config_file/mpv_shaders/CAS-scaled.glsl"

	mkdir -p "$ME/.config/nvim/lua"
	replace_symbols_link "$ME/.config/nvim/lua/lazy.lua" "$SH_FOOT/config_file/nvim/lua/lazy.lua"
	replace_symbols_link "$ME/.config/nvim/lua/plugins.lua" "$SH_FOOT/config_file/nvim/lua/plugins.lua"
	replace_symbols_link "$ME/.config/nvim/lua/plugins_helper.lua" "$SH_FOOT/config_file/nvim/lua/plugins_helper.lua"
	replace_symbols_link "$ME/.config/nvim/lua/gtrans.lua" "$SH_FOOT/config_file/nvim/lua/gtrans.lua"

	for file in "$SCRIPT_DIR"/snippets/*.snippets; do
		[ -e "$file" ] || continue
		file_name="$(basename "$file")"
		if [ -d "$ME/.local/share/nvim/lazy/vim-snippets/UltiSnips" ]; then
			#lazy.nvim的目录(优先)
			local plug_path="$ME/.local/share/nvim/lazy/vim-snippets/UltiSnips"
		else
			#vim-plug的目录
			local plug_path="$ME/.config/nvim/plugged/vim-snippets/UltiSnips"
		fi
		replace_symbols_link "${plug_path}/$file_name" "$file"
	done
}

replace_symbols_link() {
	local file="$1"
	local really_file="$2"
	if [ ! -f "$really_file" ]; then
		echo -e "\033[31m Don't find the $really_file\033[0m"
		exit 1
	fi
	if [[ -L "$file" ]] || [[ -f "$file" ]]; then
		local date
		date=$(date +"%Y%m%d%H%M%S")
		mv "$file" "$TMP/$(basename "$file")_$date"
		echo -e "\033[32m Replace $file done~\033[0m"
	else
		mkdir -p "$(dirname "$file")"
		echo -e "\033[33m Add $file done~\033[0m"
	fi
	ln -s "$really_file" "$file"
}

main
