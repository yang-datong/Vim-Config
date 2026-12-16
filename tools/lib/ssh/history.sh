# Shared by ssh-connect and ssh-cp. Keep legacy password records separate.
ssh_history="$HOME/.ssh_history"
key_history="$HOME/.ssh_key_history"
default_history="$HOME/.ssh_default_history"

remember_connection() (
  umask 077
  local path=$1 record=$2
  if [[ ! -f $path ]] || ! grep -Fxq -- "$record" "$path"; then
    printf '%s\n' "$record" >>"$path"
  fi
)

select_connection() {
  local -a hosts=() users=() ports=() methods=() credentials=()
  local line path host login number secret method i choice=1 label
  for path in "$key_history" "$default_history" "$ssh_history"; do
    [[ -f $path ]] || continue
    while IFS= read -r line; do
      if [[ $path == "$key_history" ]]; then
        # Keep the path last so spaces in filenames survive parsing.
        read -r host login number secret <<<"$line"
        method=key
      elif [[ $path == "$default_history" ]]; then
        read -r host login number _ <<<"$line"
        secret=
        method=default
      else
        read -r host login secret number _ <<<"$line"
        method=password
      fi
      [[ -n $host && -n $login ]] || continue
      [[ $method == default || -n $secret ]] || continue
      hosts+=("$host")
      users+=("$login")
      ports+=("${number:-22}")
      methods+=("$method")
      credentials+=("$secret")
    done < <(sort -u "$path")
  done

  local total=${#hosts[@]}
  if (( total == 0 )); then
    echo "没有连接记录，请指定 USER@HOST 或 -i IP -u USER [--key FILE | -p PASSWORD]" >&2
    return 1
  fi
  if (( total > 1 )) || [[ $1 == show ]]; then
    printf '%-6s %-18s %-14s %-6s %s\n' No. IP User Port Auth
    for ((i=0; i<total; i++)); do
      label=${methods[i]}
      if [[ $label == key ]]; then label="key (${credentials[i]##*/})"; fi
      printf '%-6s %-18s %-14s %-6s %s\n' "$((i+1))." "${hosts[i]}" "${users[i]}" "${ports[i]}" "$label"
    done
    [[ $1 != show ]] || return 0
    printf '请选择要连接的目标信息：'
    read -r choice
    if [[ ! $choice =~ ^[1-9][0-9]*$ ]] || [ "$choice" -gt "$total" ]; then
      echo '请输入有效序号' >&2
      return 1
    fi
  fi
  i=$((choice-1))
  ip=${hosts[i]}
  user=${users[i]}
  port=${ports[i]}
  if [[ ${methods[i]} == key ]]; then
    key_file=${credentials[i]}
    unset passwd
  elif [[ ${methods[i]} == default ]]; then
    unset key_file passwd
  else
    passwd=${credentials[i]}
    unset key_file
  fi
}
