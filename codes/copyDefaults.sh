
#!/bin/bash
# copyDefaults.sh:
# Copies l = 0.6 defaults from sweep.
# Copies hmax = 80 defaults from natFreq.
# Run after all simulation tasks finish.

RAW="../data/rawSim"

fmt() {
    awk -v v="$1" 'BEGIN{printf "%.6g", v}'
}

declare -A VIN=(
    [0.033]=0.061
    [0.066]=0.111
)

MULABEL=1
DISPLACEMENT=0.1
REPS=4

mkdir -p "$RAW/lSensitivity" "$RAW/meshConvergence"

# ------------------------------------------------------------
# 1. l = 0.6: copy from sweep -> lSensitivity
# Source:      w_vin_1_m.txt
# Destination: w_0.6_m.txt
# ------------------------------------------------------------

for w in 0.033 0.066; do
    src_base="$RAW/sweep/$(fmt "$w")_$(fmt "${VIN[$w]}")_1"

    for m in $(seq 1 "$REPS"); do
        src="${src_base}_${m}.txt"
        dst="$RAW/lSensitivity/$(fmt "$w")_0.6_${m}.txt"

        if [ ! -s "$src" ]; then
            echo "WARNING: source not found or empty: $src"
            continue
        fi

        if [ -s "$dst" ]; then
            echo "SKIP (already exists): $dst"
            continue
        fi

        cp "$src" "$dst" || exit 1
        echo "Copied l=0.6: w=$w repetition=$m"
    done
done

# ------------------------------------------------------------
# 2. hmax = 80: copy from natFreq -> meshConvergence
# Source:      w_mulabel_displacement.txt
# Destination: w_80_mulabel_displacement.txt
# ------------------------------------------------------------

for w in 0.033 0.044 0.066; do
    src="$RAW/natFreq/$(fmt "$w")_$(fmt "$MULABEL")_$(fmt "$DISPLACEMENT").txt"
    dst="$RAW/meshConvergence/$(fmt "$w")_80_$(fmt "$MULABEL")_$(fmt "$DISPLACEMENT").txt"

    if [ ! -s "$src" ]; then
        echo "WARNING: source not found or empty: $src"
        continue
    fi

    if [ -s "$dst" ]; then
        echo "SKIP (already exists): $dst"
        continue
    fi

    cp "$src" "$dst" || exit 1
    echo "Copied hmax=80: w=$w"
done

echo "copyDefaults complete: $(date)"
