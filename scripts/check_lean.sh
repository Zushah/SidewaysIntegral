#!/bin/sh
# Build the Lean proof and make sure it has no sorrys.
set -eu
cd "$(dirname "$0")/../lean"

lake build

axioms=$(lake env lean ../scripts/axioms.lean)
echo "$axioms"
if echo "$axioms" | grep -q sorryAx; then
    echo "FAILED: the proof has a gap (sorry)" >&2
    exit 1
fi
echo "OK: the Lean proof is complete"
