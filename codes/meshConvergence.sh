#!/bin/bash
# meshConvergence.sh: hmax != 80 -> data/rawSim/meshConvergence/w_hmax_m.txt
# hmax = 80 is copied from sweep at the end. Run sweep.sh first.

EDP="baseCode.edp"
LOG="runMeshConvergence.log"
RAW="../data/rawSim"
SLEEP_BETWEEN=5
REPS=4
VIN=0.023

echo "Start meshConvergence: $(date)" | tee -a $LOG

fmt() { awk -v v="$1" 'BEGIN{printf "%.6g", v}'; }

run() {   # run <w> <hmax>
    local w=$1 hmax=$2
    local base="$RAW/meshConvergence/$(fmt $w)_$(fmt $hmax)"
    local n=$(ls ${base}_*.txt 2>/dev/null | wc -l)
    if [ "$n" -ge "$REPS" ]; then
        echo "SKIP (ya existe): w=$w hmax=$hmax" | tee -a $LOG
        return
    fi
    echo "--- w=$w vin=$VIN hmax=$hmax ---" | tee -a $LOG
    FreeFem++ -nw -v 0 $EDP -w "$w" -vin "$VIN" -hmax "$hmax" 2>&1 | tee -a $LOG
    if [ ${PIPESTATUS[0]} -ne 0 ]; then
        echo "WARNING: failed w=$w hmax=$hmax" | tee -a $LOG
    fi
    [ "$SLEEP_BETWEEN" -gt 0 ] && sleep "$SLEEP_BETWEEN"
}

for w in 0.033 0.044 0.066; do
    for hmax in 20 40 120 160; do
        run $w $hmax
    done
done

# ── hmax = 80: copy from sweep (w_vin_1_m.txt -> w_80_m.txt) ──
mkdir -p "$RAW/meshConvergence"
for w in 0.033 0.044 0.066; do
    src_base="$RAW/sweep/$(fmt $w)_$(fmt $VIN)_1"
    files=$(ls ${src_base}_*.txt 2>/dev/null)
    if [ -z "$files" ]; then
        echo "WARNING: no files in sweep for w=$w vin=$VIN, run sweep.sh first" | tee -a $LOG
        continue
    fi
    for f in $files; do
        m=${f##*_}
        cp "$f" "$RAW/meshConvergence/$(fmt $w)_80_${m}"
    done
    echo "copied hmax=80 from sweep: w=$w" | tee -a $LOG
done

echo "meshConvergence complete: $(date)" | tee -a $LOG