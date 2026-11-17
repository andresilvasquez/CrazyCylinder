#!/bin/bash
# runAll.sh: generate all simulation data, in order
# sweep.sh must go first: lSensitivity.sh and meshConvergence.sh copy files from it.

cd "$(dirname "${BASH_SOURCE[0]}")" || exit 1
LOG="runAll.log"
SCRIPTS="dynamicSweep.sh viscoSweep.sh lSensitivity.sh natFreq.sh"

echo "Start runAll: $(date)" | tee -a $LOG

for s in $SCRIPTS; do
    echo "===== $s: $(date) =====" | tee -a $LOG
    bash "$s"
    if [ $? -ne 0 ]; then
        echo "ERROR: $s failed, aborting" | tee -a $LOG
        exit 1
    fi
done

echo "runAll complete: $(date)" | tee -a $LOG