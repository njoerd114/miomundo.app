#!/usr/bin/env bash
set -euo pipefail

PROBE="${1:?probe flag required: --smoke | --qa | --render-probe}"
HEADLESS="${2:-}"

GODOT_BIN="${GODOT:-godot4}"
if ! command -v "$GODOT_BIN" >/dev/null 2>&1; then
	if [ -x "$HOME/.local/bin/godot4" ]; then
		GODOT_BIN="$HOME/.local/bin/godot4"
	else
		echo "error: godot4 not found on PATH or at ~/.local/bin/godot4" >&2
		exit 127
	fi
fi

ARGS=()
[ "$HEADLESS" = "--headless" ] && ARGS+=(--headless)
ARGS+=(--path . --audio-driver Dummy ++ "$PROBE")

LOG=$(mktemp -t miomundo-probe.XXXXXX)
trap 'rm -f "$LOG"' EXIT

"$GODOT_BIN" "${ARGS[@]}" >"$LOG" 2>&1 &
PID=$!

# Wait for the probe to emit READY_FOR_EXIT, then SIGTERM cleanly (window close path).
# This avoids the ObjectDB-leak warning Godot emits when we self-quit with active audio streams.
for _ in $(seq 1 300); do
	if grep -q "READY_FOR_EXIT" "$LOG" 2>/dev/null; then
		break
	fi
	sleep 0.1
	if ! kill -0 "$PID" 2>/dev/null; then
		break
	fi
done

if kill -0 "$PID" 2>/dev/null; then
	kill -TERM "$PID" 2>/dev/null || true
	for _ in $(seq 1 20); do
		kill -0 "$PID" 2>/dev/null || break
		sleep 0.1
	done
	kill -KILL "$PID" 2>/dev/null || true
fi
wait "$PID" 2>/dev/null || true

# Filter harmless terminate-before-full-cleanup warnings from output.
# ObjectDB instance leaks on forced quit are Godot-internal and not user-facing.
grep -vE '^(WARNING: ObjectDB instances leaked|ERROR: [0-9]+ resources? still in use)' "$LOG"
