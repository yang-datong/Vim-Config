# Shared SSH client setup. Resolve the entry point through installed symlinks.
ssh_lib=$(dirname "${BASH_SOURCE[0]}")
source "$ssh_lib/history.sh"
source "$ssh_lib/options.sh"

init_input_info() {
  local select_mode=${1:-connect}
  if [[ -z $ip && -z $user && -z ${key_file+x} && -z ${passwd+x} && -z $port ]]; then
    select_connection "$select_mode"
  fi
  if [[ -z $ip || -z $user ]]; then
    echo 'Host and user required: specify USER@HOST or -i HOST -u USER' >&2
    return 1
  fi
  port=${port:-22}
  if [[ -n ${key_file+x} ]]; then
    if [[ -n ${passwd+x} ]]; then
      echo "--key requires host and user and cannot be combined with -p/--passwd" >&2
      return 1
    fi
    if [[ ! -f $key_file || ! -r $key_file || $key_file == *$'\n'* ]]; then
      echo "--key requires a readable private key file: $key_file" >&2
      return 1
    fi
    [[ $key_file == /* ]] || key_file="$PWD/$key_file"
    key_args=(-i "$key_file" -o IdentitiesOnly=yes -o PreferredAuthentications=publickey)
    remember_connection "$key_history" "$ip $user $port $key_file"
  elif [[ -z ${passwd+x} ]]; then
    remember_connection "$default_history" "$ip $user $port"
  fi
}

run_client() {
  local client=$1 port_flag=-P
  shift
  local -a flags=()
  [[ $client != scp ]] || flags=(-r)
  [[ $client != ssh ]] || port_flag=-p
  if [[ -n ${key_file+x} ]]; then
    [[ $client == scp ]] || record_last_connection key
    exec "$client" "${flags[@]}" "${key_args[@]}" "$port_flag" "$port" -- "$@"
  fi
  if [[ -z ${passwd+x} ]]; then
    [[ $client == scp ]] || record_last_connection default
    exec "$client" "${flags[@]}" "$port_flag" "$port" -- "$@"
  fi

  local -a options=()
  if [[ $client != scp ]]; then
    remember_connection "$ssh_history" "$ip $user $passwd $port"
    record_last_connection password
    options=(-o GSSAPIAuthentication=no -o PreferredAuthentications=password,keyboard-interactive)
  fi
  # Keep passwords out of Expect's command line and leave stdin for the terminal.
  exec expect "$ssh_lib/password.expect" "$client" "${flags[@]}" "${options[@]}" "$port_flag" "$port" -- "$@" 3<<<"$passwd"
}
