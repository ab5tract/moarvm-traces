# m6 of the review (OB90): a native call that throws while its arguments are
# marshalled leaves the call VM of dyncall (and, for a variadic call, the
# argument types block) allocated. Under LeakSanitizer one leak per throw.
use NativeCall;
sub snprintf(CArray[uint8], size_t, Str, **@args) returns int32 is native { * }
my $buffer = CArray[uint8].allocate(64);
my $thrown = 0;
for ^5 {
    # A Rat is no type a variadic argument can have.
    try { snprintf($buffer, 64, "%ld", 1.5); CATCH { default { $thrown++; note .message if $thrown == 1 } } }
}
say "variadic calls that threw: $thrown";
