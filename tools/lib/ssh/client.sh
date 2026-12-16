# Shared SSH client setup. Resolve the entry point through installed symlinks.
ssh_lib=$(dirname "${BASH_SOURCE[0]}")
source "$ssh_lib/history.sh"
source "$ssh_lib/options.sh"

init_input_info() {
  if [[ ! -v key_file && ( -z $ip || -z $user ) ]]; then
    select_connection connect
  fi
  port=${port:-22}
  if [[ -v key_file ]]; then
    if [[ -v passwd || -z $ip || -z $user ]]; then
      echo "--key requires -i and -u and cannot be combined with -p/--passwd" >&2
      return 1
    fi
    if [[ ! -f $key_file || ! -r $key_file || $key_file == *$'\n'* ]]; then
      echo "--key requires a readable private key file: $key_file" >&2
      return 1
    fi
    [[ $key_file == /* ]] || key_file="$PWD/$key_file"
    key_args=(-i "$key_file" -o IdentitiesOnly=yes -o PreferredAuthentications=publickey)
    remember_connection "$key_history" "$ip $user $port $key_file"
  elif [[ ! -v passwd ]]; then
    remember_connection "$default_history" "$ip $user $port"
  fi
}

run_client() {
  local client=$1 port_flag=-P
  shift
  local -a flags=()
  [[ $client != scp ]] || flags=(-r)
  [[ $client != ssh ]] || port_flag=-p
  if [[ -v key_file ]]; then
    exec "$client" "${flags[@]}" "${key_args[@]}" "$port_flag" "$port" -- "$@"
  fi
  if [[ ! -v passwd ]]; then
    exec "$client" "${flags[@]}" "$port_flag" "$port" -- "$@"
  fi

  local -a options=()
  if [[ $client != scp ]]; then
    remember_connection "$ssh_history" "$ip $user $passwd $port"
    options=(-o GSSAPIAuthentication=no -o PreferredAuthentications=password,keyboard-interactive)
  fi
  # Keep passwords out of Expect's command line and leave stdin for the terminal.
  exec expect "$ssh_lib/password.expect" "$client" "${flags[@]}" "${options[@]}" "$port_flag" "$port" -- "$@" 3<<<"$passwd"
}
