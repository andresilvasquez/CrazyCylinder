#!/bin/bash
# sweep.sh: regular configs -> data/rawSim/sweep/w_vin_mulabel_m.txt

EDP="baseCode.edp"
LOG="runSweep.log"
RAW="../data/rawSim"
SLEEP_BETWEEN=5   # seconds between runs (0 = no pause)
REPS=4            # repetitions per run, must match mEnd = mStart + 3

echo "Start sweep: $(date)" | tee -a $LOG

fmt() { awk -v v="$1" 'BEGIN{printf "%.6g", v}'; }   # same 6 digits FreeFem uses in names

run() {   # run <w> <vin> <mulabel>
    local w=$1 vin=$2 mu=${3:-1}
    local base="$RAW/sweep/$(fmt $w)_$(fmt $vin)_$(fmt $mu)"
    local n=$(ls ${base}_*.txt 2>/dev/null | wc -l)
    if [ "$n" -ge "$REPS" ]; then
        echo "SKIP (already exists): w=$w vin=$vin mulabel=$mu" | tee -a $LOG
        return
    fi
    echo "--- w=$w vin=$vin mulabel=$mu ---" | tee -a $LOG
    FreeFem++ -nw -v 0 $EDP -w "$w" -vin "$vin" -mulabel "$mu" 2>&1 | tee -a $LOG
    if [ ${PIPESTATUS[0]} -ne 0 ]; then
        echo "WARNING: failed w=$w vin=$vin mulabel=$mu" | tee -a $LOG
    fi
    [ "$SLEEP_BETWEEN" -gt 0 ] && sleep "$SLEEP_BETWEEN"
}

VINS="0.012 0.018 0.023 0.029 0.034 0.039 0.044 0.050 0.056 0.061 0.067 0.073 0.078 0.083 0.088 0.094 0.099 0.105 0.111 0.116 0.122 0.127 0.132 0.138 0.143 0.148 0.154 0.159"

# ── velocity sweep, mulabel=1 ─────────────────────────────────
for w in 0.044 0.066 0.033; do
    for vin in $VINS; do
        run $w $vin 1
    done
done

# ============================================================
# MU SENSITIVITY (w=0.066), mulabel=1 already covered above
# ============================================================
for vin in 0.022 0.066; do
    for mulabel in 2 5 10 20 50 100 200; do
        run 0.066 $vin $mulabel
    done
done

# ============================================================
# MU SENSITIVITY (Ur=5), mulabel=1 already covered above
# ============================================================
for mulabel in 2 5 10 20 50 100 200; do
    run 0.044 0.025 $mulabel
done

for mulabel in 2 5 10 20 50 100 200; do
    run 0.066 0.029 $mulabel
done


# ============================================================
# MU SENSITIVITY, Reynolds-equivalent: mulabel=1 and vin/mulabel
# ============================================================
for vin in 0.022 0.066; do
    for k in 2 5 10 20 50 100 200; do
        vin_eq=$(awk -v v=$vin -v k=$k 'BEGIN{printf "%.6g", v/k}')
        run 0.066 $vin_eq 1
    done
done

echo "Sweep complete: $(date)" | tee -a $LOG