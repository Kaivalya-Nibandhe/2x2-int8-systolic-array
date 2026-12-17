#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p ../logs
SEEDS=(101 202 303 404 505)
PASS=0
for seed in "${SEEDS[@]}"; do
  echo "========== REGRESSION SEED ${seed} =========="
  make run SEED="$seed"
  cp ../logs/batch3_run.log "../logs/regression_seed_${seed}.log"
  LOG="../logs/regression_seed_${seed}.log"
  if grep -q '\[SB_SUMMARY\].*PASS=18 FAIL=0' "$LOG" && \
     grep -q 'Functional Coverage: 100.00% (40/40 bins)' "$LOG"; then
    echo "REGRESSION_PASS seed=${seed}"
    PASS=$((PASS + 1))
  else
    echo "REGRESSION_FAIL seed=${seed}"
    echo "Expected PASS=18 FAIL=0 and 40/40 coverage in $LOG"
    exit 1
  fi
done
echo "REGRESSION_SUMMARY: ${PASS}/${#SEEDS[@]} seeds passed"
