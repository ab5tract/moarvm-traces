# KB2, OB50: an object of KBStructA's class is made with the members it has
# in this process (KB2_STRUCT_NAMES, comma separated: the members to bind
# and to read; a name the class does not have reads as "no such attribute")
# and -1, -2, ... are bound. Then KBStructB.moarvm is loaded, whose
# repossession stores the layout its compilation saw; the object's block
# keeps the size it was allocated with. The load is tried, so that what the
# class is afterwards shows.
use KBStructA;
my $type := nqp::atkey(KBStructHolder.WHO, 'KBStruct');
my @names := nqp::split(',', nqp::atkey(nqp::getenvhash(), 'KB2_STRUCT_NAMES'));
sub members_of($object) {
    my $out := '';
    for @names -> $name {
        try {
            $out := $out ~ ' ' ~ $name ~ '=' ~ nqp::getattr_i($object, $type, '$!' ~ $name);
            CATCH { $out := $out ~ ' ' ~ $name ~ (nqp::index(~$!, 'no attribute') >= 0 || nqp::index(~$!, 'Can not') >= 0 ?? '=no such attribute' !! '=refused (' ~ ~$! ~ ')') }
        }
    }
    $out
}
sub bind_members($object, $first_value) {
    my $value := $first_value;
    for @names -> $name {
        try { nqp::bindattr_i($object, $type, '$!' ~ $name, $value); CATCH { } }
        $value--;
    }
}
my $first := nqp::create($type);
bind_members($first, -1);
say('before:' ~ members_of($first));
try {
    nqp::loadbytecode('KBStructB.moarvm');
    say('loaded without an exception');
    CATCH { say('refused: ' ~ ~$!); }
}
say('after: ' ~ members_of($first));
my $second := nqp::create($type);
bind_members($second, -11);
say('a new object:' ~ members_of($second));
say('the first object again:' ~ members_of($first));
nqp::force_gc();
say('survived gc');
