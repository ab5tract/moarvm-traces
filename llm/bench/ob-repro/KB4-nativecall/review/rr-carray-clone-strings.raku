# Re-review of the revised KB4 proposal, in passing (not a P-item): CArray's
# copy_to (CArray.c 129-145) copies a managed array's storage block, which
# for an array of Str holds pointers to C strings the array owns, and leaves
# the clone's child_objs NULL. Both arrays then free the same strings in
# gc_cleanup (CArray.c 154-158), and an element read of the clone indexes
# a NULL child_objs (at_pos, managed arm). Plain Raku.
#   sh probe.sh kb5-zz rr-carray-clone-strings.raku
#   ASAN_OPTIONS=detect_leaks=0 PROBE_RAKUDO_BIN=<MoarVM>/.superpowers/pb/kba-zz/bin/rakudo-m \
#       sh probe.sh kb5-az rr-carray-clone-strings.raku
use NativeCall;
my $case = %*ENV<RR_CASE> // 'free';
if $case eq 'read' {
    my $original = CArray[Str].new("alpha", "beta");
    my $clone = $original.clone;
    say "clone made; reading clone[0]";
    say "clone[0] = ", $clone[0];
}
else {
    for ^2000 {
        my $original = CArray[Str].new("alpha", "beta");
        my $clone = $original.clone;
    }
    my @churn = (^200_000).map({ [$_] });
    say "2000 clones made and dropped; collections ran";
}
