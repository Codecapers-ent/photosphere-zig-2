const std = @import("std");

extern fn cCallsBack(callback: *const fn (c_int) callconv(.c) c_int, value: c_int) c_int;

// Allocates and frees through the test allocator many times, so a per-capture leak in the stack walker shows up as resident memory.
test "alloc loop" {
    var count: usize = 0;
    while (count < 200000) : (count += 1) {
        const buffer = try std.testing.allocator.alloc(u8, 16);
        std.testing.allocator.free(buffer);
    }
}

// Called from C, so the trace it prints has to walk through a C frame that has unwind info of its own.
fn zigCallback(value: c_int) callconv(.c) c_int {
    var addresses: [32]usize = undefined;
    const trace = std.debug.captureCurrentStackTrace(.{}, &addresses);
    std.debug.print("frames captured: {d}\n", .{trace.return_addresses.len});
    std.debug.dumpCurrentStackTrace(.{});
    return value * 2;
}

// Prints how many frames a capture finds and the trace itself, through a C frame, so it is plain whether stack traces still work.
test "capture through c" {
    try std.testing.expect(cCallsBack(zigCallback, 4) == 9);
}
