#!/bin/bash
# meshConvergence.sh [w] [part]
# Natural-frequency measurements for different mesh resolutions and displacements.

EDP="baseCode.edp"
RAW="../data/rawSim"
SLEEP_BETWEEN=5
NPARTS=1

VIN=0
MULABEL=1
DISPLACEMENTS=(0.1 0.15 0.2 0.25)

PART=${1:-}
LOG="runMeshConvergence_${PART:-all}.log"

fmt() {
    awk -v v="$1" 'BEGIN{printf "%.6g", v}'
}

IDX=0
mine() {
    local k=$IDX
    IDX=$((IDX+1))
    [ -z "$PART" ] || [ $((k % NPARTS)) -eq $((PART-1)) ]
}

if [ -n "$PART" ] && { ! [[ "$PART" =~ ^[0-9]+$ ]] || [ "$PART" -lt 1 ] || [ "$PART" -gt "$NPARTS" ]; }; then
    echo "ERROR: PART must be between 1 and $NPARTS"
    exit 1
fi

echo "Start meshConvergence (part=${PART:-all}): $(date)" | tee -a "$LOG"
mkdir -p "$RAW/meshConvergence" "$RAW/natFreq"

run() {
    local w=$1 hmax=$2 displacement=$3
    local outfile

    if [ "$(fmt "$hmax")" == "80" ]; then
        outfile="$RAW/natFreq/$(fmt "$w")_$(fmt "$MULABEL")_$(fmt "$displacement").txt"
    else
        outfile="$RAW/meshConvergence/$(fmt "$w")_$(fmt "$hmax")_$(fmt "$MULABEL")_$(fmt "$displacement").txt"
    fi

    if [ -s "$outfile" ]; then
        echo "SKIP (already exists): w=$w hmax=$hmax displacement=$displacement" | tee -a "$LOG"
        return
    fi

    echo "--- Natural frequency: w=$w hmax=$hmax mu=$MULABEL displacement=$displacement ---" | tee -a "$LOG"

    FreeFem++ -nw -v 0 "$EDP" \
        -w "$w" \
        -vin "$VIN" \
        -mulabel "$MULABEL" \
        -hmax "$hmax" \
        -displacement "$displacement" \
        2>&1 | tee -a "$LOG"

    local status=${PIPESTATUS[0]}

    if [ "$status" -ne 0 ]; then
        echo "WARNING: failed w=$w hmax=$hmax displacement=$displacement" | tee -a "$LOG"
    elif [ ! -s "$outfile" ]; then
        echo "WARNING: expected output not found: $outfile" | tee -a "$LOG"
    fi

    [ "$SLEEP_BETWEEN" -gt 0 ] && sleep "$SLEEP_BETWEEN"
}

for w in 0.033 0.044 0.066; do
    for hmax in 20 40 120 160; do
        for displacement in "${DISPLACEMENTS[@]}"; do
            mine || continue
            run "$w" "$hmax" "$displacement"
        done
    done
done

echo "meshConvergence complete: $(date)" | tee -a "$LOG"