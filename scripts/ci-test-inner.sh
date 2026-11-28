#!/usr/bin/env bash
# Runs the Monkey C unit tests headlessly. Intended to run inside the CI image
# (docker/ci.Dockerfile); see `make test`.
set -euo pipefail

cd "$(dirname "$0")/.."

DEVICE="${DEVICE:-venu445mm}"
PRG="bin/ci-test-${DEVICE}.prg"
UNIT_LOG="${UNIT_LOG:-/tmp/wake-me-at-unit.log}"

mkdir -p bin build

if [ ! -f build/developer_key.der ]; then
    echo "Creating developer key"
    openssl genrsa -out build/developer_key.pem 4096
    openssl pkcs8 -topk8 -inform PEM -outform DER \
        -in build/developer_key.pem -out build/developer_key.der -nocrypt
fi

echo "== Compiling unit tests for ${DEVICE}"
monkeyc -f monkey.jungle -d "$DEVICE" -o "$PRG" \
    -y build/developer_key.der -w -l 1 -t

cleanup() {
    [ -n "${SIM_PID:-}" ] && kill "$SIM_PID" 2>/dev/null || true
    [ -n "${XVFB_PID:-}" ] && kill "$XVFB_PID" 2>/dev/null || true
    rm -f /tmp/.X99-lock
}
trap cleanup EXIT

echo "== Starting Xvfb and simulator"
Xvfb :99 -screen 0 1280x1024x24 >/tmp/wake-me-at-xvfb.log 2>&1 &
XVFB_PID=$!
export DISPLAY=:99
sleep 1

simulator >/tmp/wake-me-at-sim.log 2>&1 &
SIM_PID=$!
sleep 8

echo "== Running tests"
set +e
timeout 120 monkeydo "$PRG" "$DEVICE" -t >"$UNIT_LOG" 2>&1
STATUS=$?
set -e

cat "$UNIT_LOG"

if grep -q "PASSED (passed=" "$UNIT_LOG" && grep -q "failed=0" "$UNIT_LOG"; then
    echo "== Unit tests passed"
    exit 0
fi

echo "== Unit tests failed or produced no result (monkeydo exit ${STATUS})" >&2
exit 1
