#!/usr/bin/env bash
# Run from any directory. Engine assertion failures can still exit with code 0.
set -euo pipefail
cd "$(dirname "$0")/.."
export XDG_DATA_HOME="$PWD/.godot/test-data"
export XDG_CONFIG_HOME="$PWD/.godot/test-config"
mkdir -p "$XDG_DATA_HOME" "$XDG_CONFIG_HOME"
for entry in controller:200 region:700 gifts:4 bell:4 story:4 save:4 settings:4 audio:2000 play:900 routes:3500; do
    test_name="${entry%:*}"
    frames="${entry#*:}"
    log=".godot/$test_name.log"
    flags=(--fixed-fps 60)
    if [[ "$test_name" == audio ]]; then
        flags=()
    fi
    if ! godot --headless "${flags[@]}" --quit-after "$frames" -s "tests/$test_name.gd" > "$log" 2>&1 ||
        grep -Eq 'ERROR:|WARNING:' "$log" || ! grep -q '^PASS ' "$log"; then
        cat "$log"
        exit 1
    fi
    grep '^PASS ' "$log"
done
