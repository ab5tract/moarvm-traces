//! P6opaque campaign (po), Task 6's fix wave (OB232): a file that uses the
//! declaration of declaration.zig and defines nothing for it. Does its
//! object refer to the symbol? Built by run.sh with each backend.
const declaration = @import("declaration.zig");
export fn caller(p: ?*anyopaque) c_int {
    return declaration.user(p);
}
