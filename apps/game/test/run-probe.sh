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

READY=0
for _ in $(seq 1 300); do
	if grep -q "READY_FOR_EXIT" "$LOG" 2>/dev/null; then
		READY=1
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
set +e
wait "$PID"
GODOT_EXIT=$?
set -e

# Expected exit codes:
#   - 0: clean self-quit by probe (old behaviour, still honored)
#   - 143 (128+15): SIGTERMed by us after READY_FOR_EXIT — normal path
#   - Anything else: real failure, propagate
EXIT_CODE=0
if [ "$READY" = "1" ]; then
	case "$GODOT_EXIT" in
		0|143) EXIT_CODE=0 ;;
		*)     EXIT_CODE=$GODOT_EXIT ;;
	esac
else
	EXIT_CODE="${GODOT_EXIT:-1}"
	if [ "$EXIT_CODE" = "0" ]; then
		EXIT_CODE=2
	fi
fi

# Genuine script errors or failed assertions ALWAYS fail the run, even if
# Godot exited 0 or got SIGTERMed cleanly after the probe crashed.
if grep -qE "SCRIPT ERROR|Failed to load script|ERROR: Parse Error|ERROR: Compile Error" "$LOG"; then
	EXIT_CODE=3
fi

# Godot's internal cleanup-order bug emits these after forced quit even when
# no real leak exists; they are cosmetic and do not reflect probe success.
cat "$LOG" | grep -vE '^(WARNING: ObjectDB instances leaked|ERROR: [0-9]+ resources? still in use)'

if [ "$EXIT_CODE" != "0" ]; then
	echo ""
	echo "run-probe.sh: probe failed (exit=$EXIT_CODE, ready=$READY, godot_exit=$GODOT_EXIT)" >&2
fi

exit "$EXIT_CODE"
