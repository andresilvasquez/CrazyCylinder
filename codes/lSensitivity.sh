#!/bin/bash
# lSensitivity.sh: l != 0.6 -> data/rawSim/lSensitivity/w_l_m.txt
# l = 0.6 is copied from sweep at the end. Run sweep.sh first.

EDP="baseCode.edp"
LOG="runLSensitivity.log"
RAW="../data/rawSim"
SLEEP_BETWEEN=5
REPS=4
VIN=0.023

echo "Start lSensitivity: $(date)" | tee -a $LOG

fmt() { awk -v v="$1" 'BEGIN{printf "%.6g", v}'; }

run() {   # run <w> <l>
    local w=$1 l=$2
    local base="$RAW/lSensitivity/$(fmt $w)_$(fmt $l)"
    local n=$(ls ${base}_*.txt 2>/dev/null | wc -l)
    if [ "$n" -ge "$REPS" ]; then
        echo "SKIP (already exists): w=$w l=$l" | tee -a $LOG
        return
    fi
    echo "--- w=$w vin=$VIN l=$l ---" | tee -a $LOG
    FreeFem++ -nw -v 0 $EDP -w "$w" -vin "$VIN" -l "$l" 2>&1 | tee -a $LOG
    if [ ${PIPESTATUS[0]} -ne 0 ]; then
        echo "WARNING: failed w=$w l=$l" | tee -a $LOG
    fi
    [ "$SLEEP_BETWEEN" -gt 0 ] && sleep "$SLEEP_BETWEEN"
}

for w in 0.033 0.066; do
    for l in 0.4 0.5 0.7 0.8; do
        run $w $l
    done
done

# ── l = 0.6: copy from sweep (w_vin_1_m.txt -> w_0.6_m.txt) ───
mkdir -p "$RAW/lSensitivity"
for w in 0.033 0.066; do
    src_base="$RAW/sweep/$(fmt $w)_$(fmt $VIN)_1"
    files=$(ls ${src_base}_*.txt 2>/dev/null)
    if [ -z "$files" ]; then
        echo "WARNING: no files in sweep for w=$w vin=$VIN, run sweep.sh first" | tee -a $LOG
        continue
    fi
    for f in $files; do
        m=${f##*_}
        cp "$f" "$RAW/lSensitivity/$(fmt $w)_0.6_${m}"
    done
    echo "copied l=0.6 from sweep: w=$w" | tee -a $LOG
done

echo "lSensitivity complete: $(date)" | tee -a $LOG