#!/bin/bash
# dynamicSweep.sh [part]: mulabel=1 velocity sweep -> data/rawSim/sweep/w_vin_1_m.txt
EDP="baseCode.edp"; RAW="../data/rawSim"; SWEEP_DIR="sweep"
SLEEP_BETWEEN=0; REPS=4; NPARTS=6

PART=${1:-}
LOG="runDynamicSweep_${PART:-all}.log"
IDX=0
IDX=0
mine() {
    local k=$IDX
    IDX=$((IDX+1))
    [ -z "$PART" ] || [ $((k % NPARTS)) -eq $((PART-1)) ]
}
fmt() { awk -v v="$1" 'BEGIN{printf "%.6g", v}'; }

echo "Start dynamicSweep (part=${PART:-all}): $(date)" | tee -a "$LOG"

run() {   # run <w> <vin> <mulabel>
    local w=$1 vin=$2 mu=${3:-1}
    local base="$RAW/$SWEEP_DIR/$(fmt $w)_$(fmt $vin)_$(fmt $mu)"
    local n=$(ls ${base}_*.txt 2>/dev/null | wc -l)
    if [ "$n" -ge "$REPS" ]; then echo "SKIP (already exists): w=$w vin=$vin mulabel=$mu" | tee -a $LOG; return; fi
    echo "--- w=$w vin=$vin mulabel=$mu ---" | tee -a $LOG
    FreeFem++ -nw -v 0 $EDP -w "$w" -vin "$vin" -mulabel "$mu" -isVisc 1 2>&1 | tee -a $LOG
    if [ ${PIPESTATUS[0]} -ne 0 ]; then echo "WARNING: failed w=$w vin=$vin mulabel=$mu" | tee -a $LOG; fi
    [ "$SLEEP_BETWEEN" -gt 0 ] && sleep "$SLEEP_BETWEEN"
}

VINS="0.012 0.018 0.023 0.029 0.034 0.039 0.044 0.050 0.056 0.061 0.067 0.073 0.078 0.083 0.088 0.094 0.099 0.105 0.111 0.116 0.122 0.127 0.132 0.138 0.143 0.148 0.154 0.159"

for w in 0.220 0.044 0.066 0.033; do
    for vin in $VINS; do
        mine || continue
        run "$w" "$vin" 1
    done
done

echo "dynamicSweep complete: $(date)" | tee -a $LOG