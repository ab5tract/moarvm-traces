# KB4, OB58: a second compose of a type of one of the six REPRs that take
# any compose, while an object of the type exists. KB4_RECOMPOSE names the
# REPR (CArray, MultiDimArray, NativeRef, CStruct, CPPStruct, CUnion);
# KB4_SECOND is "other" (the second compose gives another layout), "same"
# (it gives the layout the type has) or "fails" (it is refused by the
# REPR's own check of its input, after the type was composed once).
# KB4_ROUNDS (default 1) repeats the second compose: under LeakSanitizer the
# REPR data that each stored over is reported when the process ends.
# The object made before the second compose is read before and after it.
native kb_int8  is repr('P6int') { }
native kb_int64 is repr('P6int') { }
native kb_int4  is repr('P6int') { }
class KBHolder { has $!sample; }
nqp::composetype(kb_int8,  nqp::hash('integer', nqp::hash('bits', 8,  'unsigned', 0)));
nqp::composetype(kb_int64, nqp::hash('integer', nqp::hash('bits', 64, 'unsigned', 0)));
nqp::composetype(kb_int4,  nqp::hash('integer', nqp::hash('bits', 4,  'unsigned', 0)));
my $repr   := nqp::atkey(nqp::getenvhash(), 'KB4_RECOMPOSE');
my $second := nqp::atkey(nqp::getenvhash(), 'KB4_SECOND');
my $rounds := +(nqp::atkey(nqp::getenvhash(), 'KB4_ROUNDS') || 1);
my $type := KBHolder.HOW.new_type(:name('KB' ~ $repr), :repr($repr));
sub struct_protocol($member_type) {
    nqp::hash('attribute', [[$type, [nqp::hash('name', '$!a', 'type', $member_type), nqp::hash('name', '$!b', 'type', kb_int8)], []]])
}
my $first_protocol; my $other_protocol; my $failing_protocol;
my $object; my &show;
if $repr eq 'CArray' {
    $first_protocol   := nqp::hash('array', nqp::hash('type', kb_int64));
    $other_protocol   := nqp::hash('array', nqp::hash('type', kb_int8));
    $failing_protocol := nqp::hash('array', nqp::hash('type', kb_int4));
    nqp::composetype($type, $first_protocol);
    $object := nqp::create($type);
    nqp::bindpos_i($object, 0, 1); nqp::bindpos_i($object, 1, 2); nqp::bindpos_i($object, 2, 3);
    &show := sub () { 'elements ' ~ nqp::atpos_i($object, 0) ~ ',' ~ nqp::atpos_i($object, 1) ~ ',' ~ nqp::atpos_i($object, 2) };
}
elsif $repr eq 'MultiDimArray' {
    $first_protocol   := nqp::hash('array', nqp::hash('dimensions', 2, 'type', kb_int8));
    $other_protocol   := nqp::hash('array', nqp::hash('dimensions', 1, 'type', kb_int8));
    $failing_protocol := nqp::hash('array', nqp::hash('dimensions', 0, 'type', kb_int8));
    nqp::composetype($type, $first_protocol);
    $object := nqp::create($type);
    nqp::setdimensions($object, nqp::list_i(2, 4));
    nqp::bindposnd_i($object, nqp::list_i(1, 3), 7);
    &show := sub () { 'dimensions ' ~ nqp::numdimensions($object) ~ ', element (1,3) ' ~ nqp::atposnd_i($object, nqp::list_i(1, 3)) };
}
elsif $repr eq 'NativeRef' {
    $first_protocol   := nqp::hash('nativeref', nqp::hash('type', int, 'refkind', 'lexical'));
    $other_protocol   := nqp::hash('nativeref', nqp::hash('type', num, 'refkind', 'attribute'));
    $failing_protocol := nqp::hash('nativeref', nqp::hash('type', int, 'refkind', 'nothing'));
    nqp::composetype($type, $first_protocol);
    &show := sub () { 'no object (a reference is made by the lexical reference ops for the type the HLL names)' };
}
else {
    $first_protocol   := struct_protocol(kb_int64);
    $other_protocol   := struct_protocol(kb_int8);
    $failing_protocol := struct_protocol(kb_int4);
    nqp::composetype($type, $first_protocol);
    $object := nqp::create($type);
    nqp::bindattr_i($object, $type, '$!a', 0x0102030405060708); nqp::bindattr_i($object, $type, '$!b', 5);
    &show := sub () { 'size ' ~ nqp::nativecallsizeof($type) ~ ', a=' ~ nqp::getattr_i($object, $type, '$!a') ~ ' b=' ~ nqp::getattr_i($object, $type, '$!b') };
}
say('before: ' ~ show());
my $protocol := $second eq 'same' ?? $first_protocol !! $second eq 'fails' ?? $failing_protocol !! $other_protocol;
my $accepted := 0; my $refused := 0; my $message := '';
my $round := 0;
while $round < $rounds {
    try { nqp::composetype($type, $protocol); $accepted++; CATCH { $refused++; $message := ~$! } }
    $round++;
}
say('the second compose (' ~ $second ~ '), ' ~ $rounds ~ ' times: accepted ' ~ $accepted ~ ', refused ' ~ $refused ~ ($refused ?? ': ' ~ nqp::join(' / ', nqp::split("\n", $message)) !! ''));
try { say('after:  ' ~ show()); CATCH { say('after:  refused: ' ~ ~$!) } }
if $object {
    try { my $new := nqp::create($type); say('a new object can be made'); CATCH { say('a new object: refused: ' ~ ~$!) } }
}
