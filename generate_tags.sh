#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat <<'EOF'
Usage: ./generate_tags.sh [options]

Generate ctags for Verilog/SystemVerilog source files.

Options:
  -r, --root DIR       Root directory to scan (default: current directory)
  -o, --output FILE    Output tag file (default: tags)
  -e, --exclude DIR    Exclude directory (can be used multiple times)
                       Default excludes: sim cov svn .svn .git .hg .idea .vscode
  -h, --help           Show this help message

Examples:
  ./generate_tags.sh
  ./generate_tags.sh -r ./rtl -e build -e out -o tags.verilog
EOF
}

ROOT_DIR="."
TAG_FILE="tags"
declare -a EXCLUDES=()
DEFAULT_EXCLUDES=(sim cov svn .svn .git .hg .idea .vscode)

while [[ $# -gt 0 ]]; do
  case "$1" in
    -r|--root)
      [[ $# -lt 2 ]] && { echo "Error: missing value for $1" >&2; exit 1; }
      ROOT_DIR="$2"
      shift 2
      ;;
    -o|--output)
      [[ $# -lt 2 ]] && { echo "Error: missing value for $1" >&2; exit 1; }
      TAG_FILE="$2"
      shift 2
      ;;
    -e|--exclude)
      [[ $# -lt 2 ]] && { echo "Error: missing value for $1" >&2; exit 1; }
      EXCLUDES+=("$2")
      shift 2
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "Error: unknown argument: $1" >&2
      usage >&2
      exit 1
      ;;
  esac
done

EXCLUDES=("${DEFAULT_EXCLUDES[@]}" "${EXCLUDES[@]-}")

if ! command -v ctags >/dev/null 2>&1; then
  echo "Error: ctags is not installed or not in PATH." >&2
  exit 1
fi

if [[ ! -d "$ROOT_DIR" ]]; then
  echo "Error: root directory does not exist: $ROOT_DIR" >&2
  exit 1
fi

TMP_LIST="$(mktemp)"
trap 'rm -f "$TMP_LIST"' EXIT

FILE_FILTER=( -type f \( -name '*.v' -o -name '*.vh' -o -name '*.sv' -o -name '*.svh' \) )

if (( ${#EXCLUDES[@]} > 0 )); then
  EXCLUDE_FILTER=()
  for dir in "${EXCLUDES[@]}"; do
    clean="${dir%/}"
    [[ -z "$clean" ]] && continue

    if [[ "$clean" = /* ]]; then
      EXCLUDE_FILTER+=( -not -path "$clean" -not -path "$clean/*" )
    else
      EXCLUDE_FILTER+=( -not -path "*/$clean" -not -path "*/$clean/*" )
    fi
  done

  find "$ROOT_DIR" "${EXCLUDE_FILTER[@]}" "${FILE_FILTER[@]}" -print > "$TMP_LIST"
else
  find "$ROOT_DIR" "${FILE_FILTER[@]}" -print > "$TMP_LIST"
fi

if [[ ! -s "$TMP_LIST" ]]; then
  echo "No Verilog/SystemVerilog files found under: $ROOT_DIR"
  exit 0
fi

CTAGS_ARGS=(
  -f "$TAG_FILE"
  --languages=Verilog,SystemVerilog
  --fields=+iaS
  --sort=yes
  -L "$TMP_LIST"
)

ctags "${CTAGS_ARGS[@]}"

echo "Tags generated: $TAG_FILE"
echo "Scanned root: $ROOT_DIR"
if (( ${#EXCLUDES[@]} > 0 )); then
  echo "Excluded directories: ${EXCLUDES[*]}"
fi
