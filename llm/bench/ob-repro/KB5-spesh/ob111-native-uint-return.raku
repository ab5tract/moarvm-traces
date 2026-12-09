# OB111 (KB5 Step 0): a native sub whose return type is unsigned (ulong,
# ulonglong, uint64) and whose result is wanted as an object gets the value
# boxed as a signed integer: MVM_args_set_dispatch_result_uint
# (src/core/args.c) boxes with autobox_int, not autobox_uint. strtoul and
# strtoull of "18446744073709551615" return ULONG_MAX; assigned to a native
# uint it is right, as an object it is -1.
# Run: rakudo-m -I<rakudo>/lib ob111-native-uint-return.raku
use NativeCall;
sub strtoul(Str, Pointer, int32 --> ulong) is native {*}
sub strtoull(Str, Pointer, int32 --> ulonglong) is native {*}
sub strtoull-as-uint64(Str, Pointer, int32 --> uint64) is native is symbol('strtoull') {*}
my $as-object = strtoul("18446744073709551615", Pointer, 10);
say "strtoul (--> ulong) into a scalar: $as-object";
my uint $as-native = strtoul("18446744073709551615", Pointer, 10);
say "strtoul (--> ulong) into a native uint: $as-native";
say "strtoull (--> ulonglong) in a string: {strtoull("18446744073709551615", Pointer, 10)}";
say "strtoull (--> uint64) in a string: {strtoull-as-uint64("18446744073709551615", Pointer, 10)}";
my $last; for ^100000 { $last = strtoull-as-uint64("18446744073709551615", Pointer, 10) }
say "after 100000 calls: $last";
