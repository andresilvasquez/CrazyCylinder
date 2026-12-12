
#!/bin/bash
# runAll.sh [part]
# Runs all simulation sweeps, optionally restricted to one partition.

set -o pipefail

cd "$(dirname "${BASH_SOURCE[0]}")" || exit 1

PART=${1:-}
LOG="runAll_${PART:-all}.log"

SCRIPTS=(
    dynamicSweep.sh
    viscousSweep.sh
    lSensitivity.sh
    natFreq.sh
    meshConvergence.sh
    copyDefaults.sh
)

# Validate PART
if [ -n "$PART" ] && { ! [[ "$PART" =~ ^[0-9]+$ ]] || [ "$PART" -lt 1 ] || [ "$PART" -gt 6 ]; }; then
    echo "ERROR: PART must be an integer between 1 and 6."
    exit 1
fi

echo "Start runAll (part=${PART:-all}): $(date)" | tee -a "$LOG"

for script in "${SCRIPTS[@]}"; do
    echo "===== $script: $(date) =====" | tee -a "$LOG"

    if ! bash "$script" "$PART" 2>&1 | tee -a "$LOG"; then
        echo "ERROR: $script failed. Aborting." | tee -a "$LOG"
        exit 1
    fi
done

echo "runAll complete: $(date)" | tee -a "$LOG"
