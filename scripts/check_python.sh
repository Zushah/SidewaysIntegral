#!/bin/sh
# Run the Python symbolic and numeric checks.
set -eu
cd "$(dirname "$0")/.."
PYTHON=${PYTHON:-python3}

"$PYTHON" python/verify_symbolic.py
echo
"$PYTHON" python/verify_numeric.py
echo
echo "OK: all Python checks passed"
