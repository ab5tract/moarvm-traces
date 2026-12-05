const std = @import("std");
const entries = .{ .{ "a", @as(u8, 1) }, .{ "bc", @as(u32, 2) }, .{ "def", @as(f64, 3) } };
comptime {
    var total: usize = 0;
    for (entries) |entry| total += entry[0].len;
    std.debug.assert(total == 6);
}
test "a plain for over a tuple of different types, in a comptime block" {
    try std.testing.expect(true);
}
