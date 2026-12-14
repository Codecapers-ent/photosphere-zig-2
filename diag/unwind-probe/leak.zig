const std = @import("std");

// Leaks on purpose, so the test allocator's leak report can be read for its stack trace.
test "deliberate leak" {
    const buffer = try std.testing.allocator.alloc(u8, 16);
    _ = buffer;
}
