#!/bin/bash
# viscousSweep.sh [part]: viscosity sweep at the reference velocity of each w

EDP="baseCode.edp"; RAW="../data/rawSim"; SWEEP_DIR="sweep"
REPS=4; NPARTS=1; SLEEP_BETWEEN=0

PART=${1:-}
LOG="runViscousSweep_${PART:-all}.log"

IDX=0
mine() {
    local k=$IDX
    IDX=$((IDX+1))
    [ -z "$PART" ] || [ $((k % NPARTS)) -eq $((PART-1)) ]
}
fmt() { awk -v v="$1" 'BEGIN{printf "%.6g", v}'; }

declare -A VREF=( [0.066]=0.045 [0.044]=0.041 [0.033]=0.023 )

echo "Start viscousSweep (part=${PART:-all}): $(date)" | tee -a $LOG

run() {   # run <w> <vin> <mulabel>
    local w=$1 vin=$2 mu=$3
    local base="$RAW/$SWEEP_DIR/$(fmt $w)_$(fmt $vin)_$(fmt $mu)"
    local n=$(ls ${base}_*.txt 2>/dev/null | wc -l)
    if [ "$n" -ge "$REPS" ]; then echo "SKIP (already exists): w=$w vin=$vin mulabel=$mu" | tee -a $LOG; return; fi
    echo "--- w=$w vin=$vin mulabel=$mu ---" | tee -a $LOG
    FreeFem++ -nw -v 0 $EDP -w "$w" -vin "$vin" -mulabel "$mu" 2>&1 | tee -a $LOG
    if [ ${PIPESTATUS[0]} -ne 0 ]; then echo "WARNING: failed w=$w vin=$vin mulabel=$mu" | tee -a $LOG; fi
    [ "$SLEEP_BETWEEN" -gt 0 ] && sleep "$SLEEP_BETWEEN"
}

for w in 0.066 0.044 0.033; do
    for mulabel in 1 5 9 14 18 22 26 30 34 38 42; do
        mine || continue
        run $w ${VREF[$w]} $mulabel
    done
done

echo "viscousSweep complete: $(date)" | tee -a $LOG