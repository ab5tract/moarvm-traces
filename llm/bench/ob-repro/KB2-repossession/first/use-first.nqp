# KB2, P9 of Task 3 (kb-p6opaque.md): a repossession that gives a type its
# first layout (write-first.nqp has the other half and says why the contexts
# are made by hand). This process makes the context 'kb2-first-layout-a'
# with a type KBFirst as its object 0. KB2_SLOTS says what the type has
# here:
#   none   it is not composed: no REPR data, and a size of 0. The serializer
#          refuses the context for that, after it has put the type's STable
#          into the context, which is what the repossession needs.
#   <n>    it is composed with n object attributes ('$!slot0' ...).
# Then KBFirstB.serialized is read into the context 'kb2-first-layout-b':
# its row repossesses the STable and holds a layout of three attributes.
# For a type without REPR data that is its first layout, and the size of an
# object has to come with it: the program makes objects, binds and reads the
# three attributes, and collects.
my $slots_text := nqp::atkey(nqp::getenvhash(), 'KB2_SLOTS');
my $context_a := nqp::createsc('kb2-first-layout-a');
my $type := nqp::newtype(NQPMu, 'P6opaque');
nqp::setdebugtypename($type, 'KBFirst');
if $slots_text ne 'none' {
    my @attributes;
    my int $slot := 0;
    while $slot < +$slots_text {
        nqp::push(@attributes, nqp::hash('name', '$!slot' ~ $slot));
        $slot := $slot + 1;
    }
    nqp::composetype($type, nqp::hash('attribute', nqp::list(nqp::list($type, @attributes, nqp::list()))));
}
nqp::scsetobj($context_a, 0, $type);
nqp::setobjsc($type, $context_a);
try {
    nqp::serialize($context_a, nqp::list_s());
    say('the first context: serialized');
    CATCH { say('the first context: ' ~ ~$!); }
}
sub show($label) {
    my $out := $label ~ ':';
    try {
        my $object := nqp::create($type);
        $out := $out ~ ' created;';
        my int $slot := 0;
        while $slot < 3 {
            try {
                nqp::bindattr($object, $type, '$!slot' ~ $slot, 'value' ~ $slot);
                $out := $out ~ ' slot' ~ $slot ~ '=' ~ nqp::getattr($object, $type, '$!slot' ~ $slot);
                CATCH { $out := $out ~ ' slot' ~ $slot ~ ': ' ~ nqp::substr(~$!, 0, 40) ~ ';'; }
            }
            $slot := $slot + 1;
        }
        CATCH { $out := $out ~ ' create: ' ~ ~$!; }
    }
    say($out);
}
show('before');
my @lines := nqp::split("\n", slurp('KBFirstB.serialized'));
my $serialized_b := nqp::shift(@lines);
my $heap_b := nqp::list_s(nqp::null_s());
for @lines { nqp::push_s($heap_b, $_); }
# Two collections first, so the types made above are in the old generation: since OB121's
# refusal (Task 6, ruling S2 B) a load that repossesses a young STable is refused, and this
# program is about P9's layout check, not about young targets (amended 2026-12-09).
nqp::force_gc();
nqp::force_gc();
my $context_b := nqp::createsc('kb2-first-layout-b');
try {
    nqp::deserialize($serialized_b, $context_b, $heap_b, nqp::list(), nqp::null());
    say('loaded without an exception');
    CATCH { say('refused: ' ~ ~$!); }
}
show('after ');
# Objects enough to fill the nursery more than once, each with its three
# attributes bound, when the type can make them.
my @kept;
my int $made := 0;
try {
    while $made < 200000 {
        my $object := nqp::create($type);
        nqp::bindattr($object, $type, '$!slot2', 'kept');
        if $made % 1000 == 0 { nqp::push(@kept, $object); }
        $made := $made + 1;
    }
    CATCH { }
}
nqp::force_gc();
my int $right := 0;
for @kept { if nqp::getattr($_, $type, '$!slot2') eq 'kept' { $right := $right + 1; } }
say('objects made: ' ~ $made ~ '; of ' ~ nqp::elems(@kept) ~ ' kept, ' ~ $right ~ ' read back');
say('survived gc');
