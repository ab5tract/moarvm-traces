# Second revision of the KB4 proposal (the re-review's "not checked": the
# JIT's native-call path and the refresh). The interpreter runs a native call
# through MVM_nativecall_dispatch, which refreshes every object argument
# (nativecall_dyncall.c 875); the JIT emits the call itself
# (MVM_jit_emit_runnativecall, emit.dasc 3487) and calls no refresh. It
# takes a CArray argument only when the argument type is exactly
# MVM_NATIVECALL_ARG_CARRAY (graph.c 3949), which is a CArray type of
# numeric elements (get_refresh_flag, nativecall.c 36-54); an array of
# pointers has the refresh flag set (type 25) and makes the JIT decline the
# call, which then runs in the interpreter and is refreshed. So this program
# is expected to count 0 with the JIT and without it: posix_memalign(void **,
# size_t, size_t) writes a new address into element 0, and the array must
# answer it after every call. With MVM_SPESH_LOG the frame shows
#   sp_runnativecall_i ... BAIL: op <sp_runnativecall_i> (type of arg 1 (1, function's 25) NYI)
# Plain Raku, libc only.
#   cases: default; MVM_JIT_DISABLE=1 (and the runner's nospesh setting)
use NativeCall;
sub posix_memalign(CArray[Pointer], size_t, size_t --> int32) is native { * }
sub free(Pointer) is native { * }
my $slots = CArray[Pointer].new;
my int $stale = 0;
my int $calls = 200_000;
sub one-call(--> Int) {
    $slots[0] = Pointer.new(8);                 # the cached child holds address 8
    posix_memalign($slots, 16, 64);             # C replaces element 0
    my $address_in_c = nativecast(CArray[size_t], $slots)[0];
    my $address_in_raku = +$slots[0];           # the child after the call
    free(Pointer.new($address_in_c));
    $address_in_raku == $address_in_c ?? 0 !! 1
}
for ^$calls { $stale = $stale + one-call() }
say "calls whose array still answered the child from before the call: $stale of $calls";
