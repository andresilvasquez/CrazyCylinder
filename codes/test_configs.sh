#!/bin/bash
# test_configs.sh: smoke test of every configuration type in baseCode.edp
# Edit baseCode.edp first: Tmax = 20 and maxSteps += 0
# Usage: ./test_configs.sh          (from the codes folder; deletes test output at the end)
#        KEEP=1 ./test_configs.sh   (keep test output to inspect it)

EDP="baseCode.edp"
RAW="../data/rawSim"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LOG="$SCRIPT_DIR/test_configs.log"
: > "$LOG"      # start with an empty log on each run
PASS=0
FAIL=0
REPS=2    # must match mEnd = mStart + (REPS-1) in baseCode.edp

# ── safety guard: refuse to run if there is already data ─────
if [ -d "$RAW" ] && [ -n "$(find "$RAW" -type f 2>/dev/null | head -n 1)" ]; then
    echo "ERROR: $RAW already contains files. Aborting so nothing is mixed with test runs."
    echo "       Empty it first, or restore your data after moving it elsewhere."
    exit 1
fi

# ── helpers ──────────────────────────────────────────────────
run() {   # run <name> <args...>
    local name=$1; shift
    echo ">>> $name: FreeFem++ $EDP $*"
    echo "=============== $name: FreeFem++ $EDP $* ===============" >> "$LOG"
    FreeFem++ -v 0 "$EDP" "$@" >> "$LOG" 2>&1
    local rc=$?
    if [ $rc -ne 0 ]; then
        echo "  FAIL: FreeFem exited with code $rc (last log lines below)"
        tail -n 8 "$LOG" | sed 's/^/        /'
        FAIL=$((FAIL+1))
    fi
}

check_count() {   # check_count <label> <dir> <glob> <expected>
    local n
    n=$(ls $2/$3 2>/dev/null | wc -l)
    if [ "$n" -eq "$4" ]; then
        echo "  ok:   $1 ($n files matching $2/$3)"
        PASS=$((PASS+1))
    else
        echo "  FAIL: $1 expected $4 files matching $2/$3, found $n"
        echo "        contents of $2:"; ls "$2" 2>/dev/null | head | sed 's/^/          /'
        FAIL=$((FAIL+1))
    fi
}

check_header() {  # check_header <label> <file>
    if [ -f "$2" ] && [ "$(head -n 1 "$2")" == "t x vx" ] && [ "$(wc -l < "$2")" -gt 5 ]; then
        echo "  ok:   $1 has header and data ($(wc -l < "$2") lines)"
        PASS=$((PASS+1))
    else
        echo "  FAIL: $1 missing, empty or without header: $2"
        FAIL=$((FAIL+1))
    fi
}

# ── 1. regular configuration -> sweep/w_vin_mulabel_m.txt ────
run regular -w 0.066 -vin 0.143 -mulabel 1
check_count  "regular"        "$RAW/sweep" "0.066_0.143_1_*.txt" $REPS
check_header "regular m=1"    "$RAW/sweep/0.066_0.143_1_1.txt"

# ── 2. same config again -> must resume at _5 ... _8 ─────────
run regular2 -w 0.066 -vin 0.143 -mulabel 1
check_count  "regular resume" "$RAW/sweep" "0.066_0.143_1_*.txt" $(REPS*2)
check_header "regular m=4"    "$RAW/sweep/0.066_0.143_1_4.txt"

# ── 3. mesh convergence -> meshConvergence/w_hmax_m.txt ──────
run mesh -w 0.066 -vin 0.143 -hmax 40
check_count  "mesh"           "$RAW/meshConvergence" "0.066_40_*.txt" $REPS
check_header "mesh m=1"       "$RAW/meshConvergence/0.066_40_1.txt"

# ── 4. l sensitivity -> lSensitivity/w_l_m.txt ───────────────
run lsens -w 0.066 -vin 0.143 -l 0.4
check_count  "l sensitivity"  "$RAW/lSensitivity" "0.066_0.4_*.txt" $REPS
check_header "l sens m=1"     "$RAW/lSensitivity/0.066_0.4_1.txt"

# ── 5. natural frequency -> natfreq/w_displacement.txt ───────
run nat -w 0.066 -displacement 0.1
check_count  "natfreq"        "$RAW/natfreq" "0.066_0.1.txt" 1
check_count  "natfreq no _m"  "$RAW/natfreq" "0.066_0.1_*.txt" 0
check_header "natfreq file"   "$RAW/natfreq/0.066_0.1.txt"

# ── 6. vtk -> vtk/w_vin_mulabel/ (txt + vtu, single run) ─────
run vtk -w 0.066 -vin 0.143 -mulabel 1 -vtk 1
check_count  "vtk txt"        "$RAW/vtk/0.066_0.143_1" "0.066_0.143_1.txt" 1
check_count  "vtk vtu"        "$RAW/vtk/0.066_0.143_1" "n_0.vtu" 1
check_header "vtk txt file"   "$RAW/vtk/0.066_0.143_1/0.066_0.143_1.txt"

# 7. no stray files: 2*REPS (regular x2) + REPS (mesh) + REPS (l) + 1 (nat) + 1 (vtk)
EXPECTED=$((4*REPS + 2))
TOTAL=$(find "$RAW" -name '*.txt' | wc -l)
if [ "$TOTAL" -eq "$EXPECTED" ]; then
    echo "  ok:   no stray files ($TOTAL txt in total)"; PASS=$((PASS+1))
else
    echo "  FAIL: expected $EXPECTED txt files in total, found $TOTAL"; FAIL=$((FAIL+1))
fi

# ── summary ──────────────────────────────────────────────────
echo
echo "================ RESULT: $PASS passed, $FAIL failed ================"
find "$RAW" | sort | head -n 60

echo "Log written to: $LOG"
[ "$FAIL" -eq 0 ]