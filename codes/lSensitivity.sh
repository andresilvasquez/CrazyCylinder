
#!/bin/bash
# lSensitivity.sh [part]: l != 0.6 -> data/rawSim/lSensitivity/w_l_m_REP.txt
# l = 0.6 is copied afterwards by copyDefaults.sh

EDP="baseCode.edp"
RAW="../data/rawSim"
SLEEP_BETWEEN=5
REPS=4
NPARTS=1

VIN=0.023

PART=${1:-}
LOG="runLSensitivity_${PART:-all}.log"

IDX=0

mine() {
    local k=$IDX
    IDX=$((IDX+1))
    [ -z "$PART" ] || [ $((k % NPARTS)) -eq $((PART-1)) ]
}

fmt() {
    awk -v v="$1" 'BEGIN{printf "%.6g", v}'
}

if [ -n "$PART" ] && { ! [[ "$PART" =~ ^[0-9]+$ ]] || [ "$PART" -lt 1 ] || [ "$PART" -gt "$NPARTS" ]; }; then
    echo "ERROR: PART must be between 1 and $NPARTS"
    exit 1
fi

echo "Start lSensitivity (part=${PART:-all}): $(date)" | tee -a "$LOG"

mkdir -p "$RAW/lSensitivity"

run() {
    local w=$1 l=$2
    local base="$RAW/lSensitivity/$(fmt "$w")_$(fmt "$l")"
    local n
    n=$(ls "${base}"_*.txt 2>/dev/null | wc -l)

    if [ "$n" -ge "$REPS" ]; then
        echo "SKIP (already exists): w=$w l=$l" | tee -a "$LOG"
        return
    fi

    echo "--- w=$w vin=$VIN l=$l ---" | tee -a "$LOG"

    FreeFem++ -nw -v 0 "$EDP" \
        -w "$w" \
        -vin "$VIN" \
        -l "$l" \
        2>&1 | tee -a "$LOG"

    local status=${PIPESTATUS[0]}

    if [ "$status" -ne 0 ]; then
        echo "WARNING: failed w=$w l=$l" | tee -a "$LOG"
    fi

    [ "$SLEEP_BETWEEN" -gt 0 ] && sleep "$SLEEP_BETWEEN"
}

for w in 0.033 0.066; do
    for l in 0.4 0.5 0.7 0.8; do
        mine || continue
        run "$w" "$l"
    done
done

echo "lSensitivity complete: $(date)" | tee -a "$LOG"
