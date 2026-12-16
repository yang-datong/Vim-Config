usage() {
  local suffix=' [--] FILE_OR_DIRECTORY'
  [[ $1 != connect ]] || suffix=' [--sftp] [USER@HOST]'
  cat <<HELP
Usage: ${0##*/} [options]$suffix
  -h, --help             Display this message
  -d, --debug            Enable shell tracing
  -v, --version          Show version
  -s, --show             List saved connections
  -i, --ip HOST          SSH host
  -u, --user USER        SSH username
  -p, --passwd PASSWORD  SSH password (omit -p and --key for default SSH auth)
      --key FILE         Private key instead of -p (requires -i and -u)
  -P, --port PORT        SSH port (default: 22)
HELP
  if [[ $1 == copy ]]; then
    echo "  -f, --file FILE        Copy target"
    echo "  -D, --directory DIR    Copy directory"
  fi
}

parse_options() {
  local mode=$1 opt
  shift
  unset ip user passwd key_file port is_sftp file_target
  OPTIND=1
  while getopts ':hdvf:D:si:u:p:P:-:' opt; do
    if [[ $opt == - ]]; then
      opt=$OPTARG
      case $opt in
        ip|user|passwd|port|key|file|directory)
          if (( OPTIND > $# )); then
            echo "Option --$opt requires an argument" >&2
            return 1
          fi
          OPTARG=${!OPTIND}
          OPTIND=$((OPTIND + 1)) ;;
        key=*) OPTARG=${opt#key=}; opt=key ;;
        help|version|debug|show|sftp) ;;
        *) echo "Invalid option: --$opt" >&2; return 1 ;;
      esac
    fi
    case $opt in
      h|help) usage "$mode"; exit 0 ;;
      v|version) echo "$0 -- Version 1.0"; exit 0 ;;
      d|debug) set -x ;;
      s|show) select_connection show; exit ;;
      i|ip) ip=$OPTARG ;;
      u|user) user=$OPTARG ;;
      p|passwd) passwd=$OPTARG ;;
      P|port) port=$OPTARG ;;
      key) key_file=$OPTARG ;;
      f|file|D|directory) file_target=$OPTARG ;;
      sftp)
        if [[ $mode != connect ]]; then echo 'Invalid option: --sftp' >&2; return 1; fi
        is_sftp=1 ;;
      :) echo "Option -$OPTARG requires an argument" >&2; return 1 ;;
      *) echo "Invalid option: -$OPTARG" >&2; return 1 ;;
    esac
  done
}
