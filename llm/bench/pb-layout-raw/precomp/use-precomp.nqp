# Loads PrecompSubbyte.moarvm and with it PrecompNatives.moarvm (the
# directory is on the module path) and
# makes objects of its classes. With an argument "last" it also binds the
# class whose last attribute is 4 bits wide (only on a build with the fix of
# area E: without it that bind writes the byte after the object).
use PrecompSubbyte;
sub MAIN(*@ARGS) {
    say('the widths of the attribute types: ' ~ PrecompSubbyte.widths);
    say('PrecompSubbyte: ' ~ PrecompSubbyte.new.bind_all.show);
    say('PrecompSubbyte, a clone: ' ~ nqp::clone(PrecompSubbyte.new.bind_all).show);
    if nqp::elems(@ARGS) > 1 && @ARGS[1] eq 'last' {
        my $first := PrecompSubbyteLast.new;
        my $second := PrecompSubbyteLast.new;
        $first.bind_all; $second.bind_all;
        nqp::force_gc();
        say('PrecompSubbyteLast: ' ~ $first.show ~ ' | ' ~ $second.show);
    }
}
