#!/usr/bin/env bash
# Test branch only: builds two tiny Zig test programs with and without unwind tables and shows, for each, the resident memory of
# 200,000 test allocator allocations, a stack trace taken through a C frame, and the test allocator's report of a deliberate leak.
set -u
cd "$(dirname "$0")"
zig build-lib ccall.c -lc -femit-bin=libccall.a
for mode in default nouw; do
    flags=""
    if [ "$mode" = nouw ]; then
        flags="-fno-unwind-tables"
    fi
    zig test probe.zig libccall.a -lc $flags --test-no-exec -femit-bin="probe-$mode"
    zig test leak.zig -lc $flags --test-no-exec -femit-bin="leak-$mode"
    echo "===== $mode: unwind info entries"
    objdump --unwind-info "probe-$mode" | grep -c "encoding"
    echo "===== $mode: probe"
    /usr/bin/time -l "./probe-$mode" 2>&1 | grep -E "frames captured|probe.zig|ccall.c|test_runner.zig|start.zig|maximum resident|passed|failed|error"
    echo "===== $mode: deliberate leak"
    "./leak-$mode" 2>&1 | tail -25
done
