#!/usr/bin/env bash
# Runs every function named test_* in <suite_dir>/*_test.sh ($root/tests by
# default). Test files run in parallel; each test runs in its own empty
# temporary directory and subshell, and output is printed in file order.
set -uo pipefail

root=$(cd "$(dirname "$0")/.." && pwd)
export root
suite_dir=${1:-$root/tests}

# shellcheck source=tests/helpers.sh
source "$root/tests/helpers.sh"

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

if [ ! -d "${JOHNS_WAY_TEMPLATE_REPO:-}" ]; then
    mkdir "$work/template-repo"
    (cd "$work/template-repo" && set -e && init_repo) || exit 1
    export JOHNS_WAY_TEMPLATE_REPO="$work/template-repo"
fi

run_file() {
    local file=$1 counts_file=$2
    local file_count=0 file_failures=0 fn tmp status
    # shellcheck source=/dev/null
    source "$file" || return 1
    for fn in $(declare -F | awk '{print $3}' | grep '^test_'); do
        file_count=$((file_count + 1))
        tmp=$(mktemp -d)
        export CLAUDE_PLUGIN_DATA="$tmp/plugin-data"
        # errexit inside the subshell makes the first failing assertion end the test.
        # Bash ignores errexit inside an if condition, so the subshell runs on its own line.
        (cd "$tmp" || exit 1; set -e; "$fn")
        status=$?
        if [ "$status" -eq 0 ]; then
            echo "ok   $fn"
        else
            echo "FAIL $fn"
            file_failures=$((file_failures + 1))
        fi
        rm -rf "$tmp"
        unset -f "$fn"
    done
    printf '%d %d\n' "$file_count" "$file_failures" > "$counts_file"
}

idx=0
files=()
pids=()
for file in "$suite_dir"/*_test.sh; do
    [ -e "$file" ] || continue
    idx=$((idx + 1))
    files+=("$file")
    (run_file "$file" "$work/$idx.counts") > "$work/$idx.out" 2>&1 &
    pids+=("$!")
done

count=0
failures=0
for ((i = 1; i <= idx; i++)); do
    wait "${pids[$((i - 1))]}"
    wait_status=$?
    cat "$work/$i.out"
    if [ "$wait_status" -eq 0 ] && [ -f "$work/$i.counts" ]; then
        read -r fc ff < "$work/$i.counts"
        count=$((count + fc))
        failures=$((failures + ff))
    else
        echo "FAIL ${files[$((i - 1))]}"
        failures=$((failures + 1))
    fi
done

echo "$count tests, $failures failures"
[ "$failures" -eq 0 ]
