#!/usr/bin/env bash
set -euo pipefail

DURATION="${1:-300}"

TARGET_USER="${SUDO_USER:-$USER}"
TARGET_HOME="$(getent passwd "$TARGET_USER" | cut -d: -f6)"
STAMP="$(date '+%Y-%m-%d_%H-%M-%S')"
DEFAULT_CSV="${TARGET_HOME}/.local/share/cpu-stats-${STAMP}.csv"
LOG_CSV="${2:-$DEFAULT_CSV}"

RAPL_FILE="/sys/class/powercap/intel-rapl:0/energy_uj"

for cmd in sensors awk jq; do
	if ! command -v "$cmd" >/dev/null 2>&1; then
		echo "Missing required tool: $cmd" >&2
		exit 1
	fi
done

if [[ ! -r "$RAPL_FILE" ]]; then
	echo "Cannot read $RAPL_FILE (run with sudo or check RAPL permissions)." >&2
	exit 1
fi

mkdir -p "$(dirname "$LOG_CSV")"
echo "timestamp,pkg_watts,avg_mhz,tctl_c,tccd1_c" >"$LOG_CSV"
if [[ -n "${SUDO_USER:-}" ]]; then
	chown "$SUDO_USER":"$SUDO_USER" "$LOG_CSV"
fi

echo "Logging to $LOG_CSV for ${DURATION}s (press Ctrl+C to stop early)..."

prev_e=$(<"$RAPL_FILE")
end_ts=$((SECONDS + DURATION))

while ((SECONDS < end_ts)); do
	sleep 1
	curr_e=$(<"$RAPL_FILE")

	if ((curr_e >= prev_e)); then
		delta_uj=$((curr_e - prev_e))
	else
		delta_uj=$(((1 << 62) - prev_e + curr_e))
	fi
	pkg_w=$(awk -v d="$delta_uj" 'BEGIN { printf "%.2f", d / 1e6 }')
	prev_e="$curr_e"

	avg_mhz=$(awk '{sum+=$1; n++} END { if (n>0) printf "%.0f", sum/n/1000; else print "0" }' \
		/sys/devices/system/cpu/cpu*/cpufreq/scaling_cur_freq 2>/dev/null || echo "0")

	read -r tctl tccd1 < <(
		sensors -j 2>/dev/null | jq -r '
      ."k10temp-pci-00c3" as $k |
      [
        ($k["Tctl"]["temp1_input"] // "NA"),
        ($k["Tccd1"]["temp2_input"] // $k["Tccd1"]["temp3_input"] // "NA")
      ] | @tsv
    '
	)

	ts=$(date -Iseconds)
	printf '%s,%s,%s,%s,%s\n' "$ts" "$pkg_w" "$avg_mhz" "$tctl" "$tccd1" >>"$LOG_CSV"
done

echo "Done. Log saved to $LOG_CSV"
