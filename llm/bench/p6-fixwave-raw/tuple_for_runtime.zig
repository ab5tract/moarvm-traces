const std = @import("std");
const entries = .{ .{ "a", @as(u8, 1) }, .{ "bc", @as(u32, 2) }, .{ "def", @as(f64, 3) } };
test "the same loop at run time" {
    var total: usize = 0;
    for (entries) |entry| total += entry[0].len;
    try std.testing.expect(total == 6);
}
