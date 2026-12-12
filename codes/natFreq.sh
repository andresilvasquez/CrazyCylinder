#!/bin/bash
# natFreq.sh [w] [part]: natural frequency simulations distributed over 6 parts

EDP="baseCode.edp"
RAW="../data/rawSim"
SLEEP_BETWEEN=0
NPARTS=1

PART=${1:-}

LOG="runNatFreq_${PART:-all}.log"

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

echo "Start natFreq (part=${PART:-all}): $(date)" | tee -a "$LOG"

run() {   # run <w> <mulabel> <displacement>
    local w=$1 mu=$2 d=$3
    local file="$RAW/natFreq/$(fmt "$w")_$(fmt "$mu")_$(fmt "$d").txt"

    if [ -f "$file" ]; then
        echo "SKIP (already exists): w=$w mulabel=$mu displacement=$d" | tee -a "$LOG"
        return
    fi

    echo "--- w=$w mulabel=$mu displacement=$d ---" | tee -a "$LOG"

    FreeFem++ -nw -v 0 "$EDP" \
        -w "$w" \
        -mulabel "$mu" \
        -displacement "$d" 2>&1 | tee -a "$LOG"

    if [ ${PIPESTATUS[0]} -ne 0 ]; then
        echo "WARNING: failed w=$w mulabel=$mu displacement=$d" | tee -a "$LOG"
    fi

    [ "$SLEEP_BETWEEN" -gt 0 ] && sleep "$SLEEP_BETWEEN"
}

for w in 0.033 0.044 0.066; do
    for d in 0.1 0.15 0.2 0.25; do
        for mulabel in 1 5 9 14 18 22 26 30 34 38 42; do
            mine || continue
            run "$w" "$mulabel" "$d"
        done
    done
done

# Unconfined natural frequencies
for d in 0.1 0.15 0.2 0.25; do
    mine || continue
    run 0.220 1 "$d"
done

echo "natFreq complete: $(date)" | tee -a "$LOG"