# Shared by ssh-connect and ssh-cp. Keep legacy password records separate.
ssh_history="$HOME/.ssh_history"
key_history="$HOME/.ssh_key_history"
default_history="$HOME/.ssh_default_history"

last_history="$HOME/.ssh_last"

remember_connection() (
  umask 077
  local path=$1 record=$2 tmp="$1.tmp.$$"
  trap 'rm -f -- "$tmp"' EXIT
  set -C
  {
    if [[ -f $path ]]; then
      grep -Fxv -- "$record" "$path" || [[ $? == 1 ]] || exit 1
    fi
    printf '%s\n' "$record"
  } >"$tmp" && mv -f "$tmp" "$path"
)

record_last_connection() (
  umask 077
  local tmp="${last_history}.tmp.$$"
  trap 'rm -f -- "$tmp"' EXIT
  set -C
  # Passwords stay in the legacy history only.
  printf '%s\t%s\t%s\t%s%s\n' "$1" "$ip" "$user" "$port" "${key_file:+$'\t'$key_file}" >"$tmp" && mv -f "$tmp" "$last_history"
)

# Populate the caller's host, login, number, method and secret fields.
parse_history_line() {
  case $1 in
    "$key_history")
      read -r host login number secret <<<"$2"
      method=key ;;
    "$default_history")
      read -r host login number _ <<<"$2"
      secret=
      method=default ;;
    *)
      read -r host login secret number _ <<<"$2"
      method=password ;;
  esac
  number=${number:-22}
  [[ -n $host && -n $login && ( $method == default || -n $secret ) ]] && validate_port "$number" 2>/dev/null
}

resolve_last_connection() {
  local path line host login number secret method newest=
  last_secret=
  if [[ -f $last_history ]]; then
    IFS=$'\t' read -r last_method last_host last_user last_port last_secret <"$last_history" || :
    if [[ -n $last_host && -n $last_user ]] && validate_port "$last_port" 2>/dev/null; then
      case $last_method in
        key) [[ -z $last_secret ]] || return 0 ;;
        default) [[ -n $last_secret ]] || return 0 ;;
        password)
          last_secret=
          if [[ -r $ssh_history ]]; then
            while IFS= read -r line || [[ -n $line ]]; do
              parse_history_line "$ssh_history" "$line" || continue
              if [[ $host == "$last_host" && $login == "$last_user" && $number == "$last_port" ]]; then
                last_secret=$secret
              fi
            done <"$ssh_history"
          fi
          [[ -z $last_secret ]] || return 0 ;;
      esac
    fi
    echo '上次连接记录无效，尝试使用最近的历史记录。' >&2
  fi

  # Legacy files have no timestamps per row. Prefer the newest usable file.
  last_method=
  for path in "$key_history" "$default_history" "$ssh_history"; do
    [[ -f $path && -r $path && -s $path ]] || continue
    [[ -z $newest || $path -nt $newest ]] || continue
    while IFS= read -r line || [[ -n $line ]]; do
      parse_history_line "$path" "$line" || continue
      newest=$path
      last_method=$method last_host=$host last_user=$login last_port=$number last_secret=$secret
    done <"$path"
  done
  [[ -n $newest ]]
}

apply_connection() {
  ip=$2 user=$3 port=$4
  unset key_file passwd
  case $1 in
    key) key_file=$5 ;;
    password) passwd=$5 ;;
  esac
}

select_connection() {
  local -a hosts=() users=() ports=() methods=() credentials=()
  local line path host login number secret method i choice=1 label
  local last_method last_host last_user last_port last_secret
  if [[ $1 == last ]]; then
    if ! resolve_last_connection; then
      echo "没有连接记录，请指定 USER@HOST 或 -i IP -u USER [--key FILE | -p PASSWORD]" >&2
      return 1
    fi
    apply_connection "$last_method" "$last_host" "$last_user" "$last_port" "$last_secret"
    echo "正在连接上次服务器: ${user}@${ip}:${port} ($last_method)" >&2
    return 0
  fi
  if [[ $1 == show ]]; then resolve_last_connection 2>/dev/null || :; fi
  for path in "$key_history" "$default_history" "$ssh_history"; do
    [[ -f $path ]] || continue
    while IFS= read -r line; do
      parse_history_line "$path" "$line" || continue
      hosts+=("$host")
      users+=("$login")
      ports+=("$number")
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
      if [[ $1 == show && ${methods[i]} == "$last_method" && ${hosts[i]} == "$last_host" &&
            ${users[i]} == "$last_user" && ${ports[i]} == "$last_port" && ${credentials[i]} == "$last_secret" ]]; then
        label+=" [last]"
      fi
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
  apply_connection "${methods[i]}" "${hosts[i]}" "${users[i]}" "${ports[i]}" "${credentials[i]}"
}
