usage() {
  local suffix=' [--] FILE_OR_DIRECTORY...'
  [[ $1 != connect ]] || suffix=' [USER@HOST[:PORT] | HOST]'
  cat <<HELP
Usage: ${0##*/} [options]$suffix
  -h, --help             Display this message
  -d, --debug            Enable shell tracing
  -v, --version          Show version
  -s, --show             List saved connections
  -i, --ip HOST          SSH host
  -u, --user USER        SSH username (required for bare HOST)
  -p, --passwd PASSWORD  SSH password (omit -p and --key for default SSH auth)
      --key FILE         Private key instead of -p (requires host and user)
  -P, --port PORT        SSH port (default: 22)
HELP
  if [[ $1 == copy ]]; then
    echo "  -f, --file FILE        Copy target (repeatable)"
    echo "  -D, --directory DIR    Copy directory (repeatable)"
  else
    cat <<HELP
  -c, --choose           Select a saved connection
      --sftp             Open SFTP instead of SSH

Without a target, reconnect to the last server. Options may follow the target.
  ${0##*/} root@server:2222
  ${0##*/} server -u root --key ~/.ssh/id_ed25519
  ${0##*/} --sftp --choose
HELP
  fi
}

validate_port() {
  if [[ ! $1 =~ ^[1-9][0-9]*$ || ${#1} -gt 5 || $1 -gt 65535 ]]; then
    echo 'Port must be an integer from 1 to 65535' >&2
    return 1
  fi
}

parse_options() {
  local mode=$1 opt arg value
  shift
  unset ip user passwd key_file port is_sftp choose_mode
  file_targets=()
  positional_args=()
  while (( $# )); do
    arg=$1
    shift
    case $arg in
      --) positional_args+=("$@"); break ;;
      --*) opt=${arg%%=*} ;;
      -?*) opt=${arg:0:2} ;;
      *) positional_args+=("$arg"); continue ;;
    esac
    case $opt in
      -i|--ip|-u|--user|-p|--passwd|-P|--port|--key|-f|--file|-D|--directory)
        if [[ $arg == --*=* ]]; then
          value=${arg#*=}
        elif [[ $arg != "$opt" ]]; then
          value=${arg:2}
        elif (( $# )); then
          value=$1
          shift
        else
          echo "Option $opt requires an argument" >&2
          return 1
        fi
        case $opt in
          -i|--ip|-u|--user|-P|--port|--key|-f|--file|-D|--directory)
            if [[ -z $value ]]; then echo "Empty value for $opt" >&2; return 1; fi ;;
        esac ;;
      -h|-v|-d|-s|-c)
        if [[ $arg != "$opt" ]]; then set -- "-${arg:2}" "$@"; fi ;;
      *) opt=$arg ;;
    esac
    case $opt in
      -h|--help) usage "$mode"; exit 0 ;;
      -v|--version) echo "$0 -- Version 1.1"; exit 0 ;;
      -d|--debug) set -x ;;
      -s|--show) select_connection show; exit ;;
      -i|--ip) ip=$value ;;
      -u|--user) user=$value ;;
      -p|--passwd) passwd=$value ;;
      -P|--port) validate_port "$value" || return 1; port=$value ;;
      --key) key_file=$value ;;
      -f|--file|-D|--directory)
        if [[ $mode != copy ]]; then echo "Invalid option: $opt" >&2; return 1; fi
        file_targets+=("$value") ;;
      -c|--choose|--sftp)
        if [[ $mode != connect ]]; then echo "Invalid option: $opt" >&2; return 1; fi
        if [[ $opt == --sftp ]]; then is_sftp=1; else choose_mode=1; fi ;;
      *) echo "Invalid option: $arg" >&2; return 1 ;;
    esac
  done
}
