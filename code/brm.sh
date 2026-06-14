#!/bin/zsh

. "$(dirname "$0")/env.sh"

usage() {
    cat <<'EOF'
brm — Brew manager

Usage: brm <command> [options]

Commands:
  snap              Snapshot current Homebrew formulae and casks
  info [options]    Compare snapshots and browse newly added packages
  history [options] Browse snapshot deltas with diff preview
  search [query]    Search package descriptions (fzf)
  list              Browse installed packages (fzf)
  import-history    Import historical snapshots from dates.txt

Options:
  -h, --help        Show this help

Examples:
  brm snap
  brm info -1
  brm history
  brm search glow
  brm list
EOF
}

cmd="${1:-}"
if [[ -z "$cmd" || "$cmd" == "-h" || "$cmd" == "--help" || "$cmd" == "help" ]]; then
    usage
    [[ -z "$cmd" || "$cmd" == "help" ]] && exit 0
    exit 0
fi
shift

case "$cmd" in
    snap)
        exec "$CODE/snap.sh" "$@"
        ;;
    info)
        exec "$CODE/info.sh" "$@"
        ;;
    history)
        exec "$CODE/history.sh" "$@"
        ;;
    search)
        exec "$CODE/search.sh" "$@"
        ;;
    list)
        exec "$CODE/list.sh" "$@"
        ;;
    import-history)
        exec "$CODE/import_history.sh" "$@"
        ;;
    *)
        echo "brm: unknown command: $cmd" >&2
        echo "Run 'brm --help' for usage." >&2
        exit 1
        ;;
esac
