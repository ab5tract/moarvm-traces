//! P6opaque campaign (po), Task 6: which exported Zig functions gdb calls
//! without a cast. Built and called by run.sh.
extern fn printf(format: [*:0]const u8, ...) c_int;
extern fn fflush(stream: ?*anyopaque) c_int;

/// Returns nothing; exported under another name, as dump.zig exports
/// dumpP6opaque as MVM_dump_p6opaque.
fn otherName(number: c_int) callconv(.c) void {
    _ = printf("void_other_name %d\n", number);
    _ = fflush(null);
}

/// Returns nothing; exported under its own name with @export.
fn void_same_name(number: c_int) callconv(.c) void {
    _ = printf("void_same_name %d\n", number);
    _ = fflush(null);
}

comptime {
    @export(&otherName, .{ .name = "void_other_name" });
    @export(&void_same_name, .{ .name = "void_same_name" });
}

/// Returns nothing; an `export fn`.
export fn void_export_fn(number: c_int) void {
    _ = printf("void_export_fn %d\n", number);
    _ = fflush(null);
}

/// Returns an integer; an `export fn`.
export fn int_export_fn(number: c_int) c_int {
    _ = printf("int_export_fn %d\n", number);
    _ = fflush(null);
    return number + 1;
}
