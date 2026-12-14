//! P6opaque campaign (po), Task 6's fix wave (OB232): as refers.zig, and
//! with a definition of the symbol that is exported hidden. Is the symbol
//! hidden in the object? Built by run.sh with each backend.
const declaration = @import("declaration.zig");
export fn caller(p: ?*anyopaque) c_int {
    return declaration.user(p);
}
fn definition(value: bool) callconv(.c) bool {
    return value;
}
comptime {
    @export(&definition, .{ .name = "declared_elsewhere", .visibility = .hidden });
}
