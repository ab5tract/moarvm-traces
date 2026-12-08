# KB2, OB51: a value of KBReprA's type is made as the type is in this
# process (KB2_REPR), then KBReprLoaded.moarvm is loaded: KBReprB.moarvm as
# it was compiled against the type with another REPR, or a copy whose
# repossession names a slot outside its STables table (damage-row.py slot).
# The load is tried, and the value is used again.
use KBReprA;
my $type := nqp::atkey(KBReprHolder.WHO, 'KBRepr');
my $repr := nqp::atkey(nqp::getenvhash(), 'KB2_REPR');
my $value;
if $repr eq 'P6int' { $value := nqp::box_i(7, $type) }
elsif $repr eq 'P6num' { $value := nqp::box_n(1.5e0, $type) }
else {
    $value := nqp::create($type);
    nqp::bindattr($value, $type, '$!first', 'one');
    nqp::bindattr($value, $type, '$!second', 'two');
}
sub show($label) {
    my $out := $label ~ ':';
    try {
        if $repr eq 'P6int' { $out := $out ~ ' width ' ~ nqp::objprimbits($type) ~ ', box=' ~ nqp::unbox_i($value) }
        elsif $repr eq 'P6num' { $out := $out ~ ' width ' ~ nqp::objprimbits($type) ~ ', box=' ~ (nqp::unbox_n($value) == 1.5e0 ?? '1.5' !! 'not 1.5') }
        else { $out := $out ~ ' first=' ~ nqp::getattr($value, $type, '$!first') ~ ' second=' ~ nqp::getattr($value, $type, '$!second') }
        CATCH { $out := $out ~ ' refused (' ~ ~$! ~ ')' }
    }
    say($out);
}
show('before');
try {
    nqp::loadbytecode('KBReprLoaded.moarvm');
    say('loaded without an exception');
    CATCH { say('refused: ' ~ ~$!); }
}
show('after ');
nqp::force_gc();
say('survived gc');
