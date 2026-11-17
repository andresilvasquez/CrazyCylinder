#!/bin/bash
# natFreq.sh: displacement != 0 -> data/rawSim/natfreq/w_displacement.txt

EDP="baseCode.edp"
LOG="runNatFreq.log"
RAW="../data/rawSim"
SLEEP_BETWEEN=5

echo "Start natFreq: $(date)" | tee -a $LOG

fmt() { awk -v v="$1" 'BEGIN{printf "%.6g", v}'; }

run() {   # run <w> <displacement>
    local w=$1 mu=$2 d=$3
    if [ -f "$RAW/natfreq/$(fmt $w)_$(fmt $mu)_$(fmt $d).txt" ]; then
        echo "SKIP (already exists): w=$w mulabel=$mu displacement=$d" | tee -a $LOG
        return
    fi
    echo "--- w=$w mulabel=$mu displacement=$d ---" | tee -a $LOG
    FreeFem++ -nw -v 0 $EDP -w "$w" -mulabel "$mu" -displacement "$d" 2>&1 | tee -a $LOG
    if [ ${PIPESTATUS[0]} -ne 0 ]; then
        echo "WARNING: failed w=$w mulabel=$mu displacement=$d" | tee -a $LOG
    fi
    [ "$SLEEP_BETWEEN" -gt 0 ] && sleep "$SLEEP_BETWEEN"
}

for w in 0.033 0.044 0.066; do
    for displacement in 0.1 0.15 0.2 0.25; do
        for mulabel in 5 9 14 18 22 26 30 34 38 42; do
            run $w $mulabel $displacement
        done
    done
done


echo "natFreq complete: $(date)" | tee -a $LOG