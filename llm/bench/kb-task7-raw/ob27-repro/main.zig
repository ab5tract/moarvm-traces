const std = @import("std");
extern threadlocal var shared_thread_local: ?*anyopaque;
extern fn read_shared_thread_local() ?*anyopaque;
var marker: u8 = 0;
fn second_thread() void {
    shared_thread_local = &marker;
    if (read_shared_thread_local() != @as(?*anyopaque, &marker)) std.process.exit(3);
}
pub fn main() void {
    shared_thread_local = &marker;
    if (read_shared_thread_local() != @as(?*anyopaque, &marker)) std.process.exit(2);
    const thread = std.Thread.spawn(.{}, second_thread, .{}) catch std.process.exit(4);
    thread.join();
}
