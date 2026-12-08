# KB2, OB50: what KBRefA's reference type is, before and after
# KBRefB.moarvm is loaded, whose repossession stores the primitive kind and
# the reference kind its compilation saw. No reference is made (nqp code
# makes none); the type is offered to a language configuration of its own
# under each of six keys, and the VM accepts it only under the key that
# names its primitive kind and reference kind (MVM_nativeref_ensure). The
# load is tried, so that what the type is afterwards shows.
use KBRefA;
my $type := nqp::atkey(KBRefHolder.WHO, 'KBRef');
my $configurations := 0;
sub show($label) {
    my $out := $label ~ ': accepted as';
    for ('int_lex_ref', 'uint_lex_ref', 'num_lex_ref', 'str_lex_ref', 'int_attr_ref', 'int_pos_ref') -> $key {
        $configurations++;
        try { nqp::sethllconfig('kb2-' ~ $configurations, nqp::hash($key, $type)); $out := $out ~ ' ' ~ $key; CATCH { } }
    }
    say($out);
}
show('before');
try {
    nqp::loadbytecode('KBRefB.moarvm');
    say('loaded without an exception');
    CATCH { say('refused: ' ~ ~$!); }
}
show('after ');
nqp::force_gc();
say('survived gc');
