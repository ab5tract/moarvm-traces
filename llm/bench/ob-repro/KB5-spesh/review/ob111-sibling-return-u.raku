# Review probe (KB5 Step 0 review): MVM_args_set_result_uint (args.c 776-818,
# the interpreter's return_u) boxes into an object context with autobox_int,
# as MVM_args_set_dispatch_result_uint (OB111) does. A Raku sub with a native
# uint return type, its result taken in an object context, no nqp:: ops.
sub all_ones(--> uint) { my uint $value = 18446744073709551615; $value }
sub all_ones_native(--> uint) { 18446744073709551615 }
my $boxed = all_ones();
my $boxed_literal = all_ones_native();
my uint $native = all_ones();
say "into a scalar: $boxed; literal: $boxed_literal; into a native uint: $native";
my $hot = 0;
$hot = all_ones() for ^200000;
say "after 200000 calls into a scalar: $hot";
