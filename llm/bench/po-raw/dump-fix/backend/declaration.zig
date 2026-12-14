//! P6opaque campaign (po), Task 6's fix wave (OB232): the shape of glibc's
//! assert as translate-c gives it to the Zig files: a function that is
//! declared and never defined, named only inside a `@sizeOf(@TypeOf(...))`
//! that is not evaluated. Built by run.sh.
pub extern fn declared_elsewhere(bool) bool;
pub fn user(p: ?*anyopaque) callconv(.c) c_int {
    _ = @sizeOf(@TypeOf(declared_elsewhere(p != @as(?*anyopaque, null))));
    return 1;
}
