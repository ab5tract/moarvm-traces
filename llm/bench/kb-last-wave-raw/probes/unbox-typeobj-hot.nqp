# OB183's siblings: the P6int, P6num and P6str spesh hooks lower unbox_* and
# decont_* on a known type into a direct read (sp_get_*) without asking
# whether the object is concrete. KBW_OP names the op: unbox_i, decont_i,
# unbox_u, decont_u (a 64-bit P6int type, unsigned for the _u ops),
# unbox_n, decont_n (a 64-bit P6num type), unbox_s, decont_s (a P6str
# type). The op is applied to the type object in a hot routine (200,000
# calls, so the specialiser logs and guards one type, a type object); the
# interpreter refuses each call. With KBW_CONCRETE=1 the op is applied to a
# boxed value instead (no lost optimisation: the spesh log shows the
# rewrite).
my str $op := nqp::atkey(nqp::getenvhash(), 'KBW_OP');
my int $concrete := nqp::atkey(nqp::getenvhash(), 'KBW_CONCRETE') eq '1';
my $type;
my $thing;
if nqp::eqat($op, '_i', 5) || nqp::eqat($op, '_i', 6) {
    $type := nqp::newtype(nqp::null(), 'P6int');
    nqp::composetype($type, nqp::hash('integer', nqp::hash('bits', 64)));
    $thing := $concrete ?? nqp::box_i(7, $type) !! $type;
}
elsif nqp::eqat($op, '_u', 5) || nqp::eqat($op, '_u', 6) {
    $type := nqp::newtype(nqp::null(), 'P6int');
    nqp::composetype($type, nqp::hash('integer', nqp::hash('bits', 64, 'unsigned', 1)));
    $thing := $concrete ?? nqp::box_u(7, $type) !! $type;
}
elsif nqp::eqat($op, '_n', 5) || nqp::eqat($op, '_n', 6) {
    $type := nqp::newtype(nqp::null(), 'P6num');
    nqp::composetype($type, nqp::hash('float', nqp::hash('bits', 64)));
    $thing := $concrete ?? nqp::box_n(7.0, $type) !! $type;
}
else {
    $type := nqp::newtype(nqp::null(), 'P6str');
    nqp::composetype($type, nqp::hash());
    $thing := $concrete ?? nqp::box_s('7', $type) !! $type;
}
sub unbox_i($t) { nqp::unbox_i($t) }
sub decont_i($t) { nqp::decont_i($t) }
sub unbox_u($t) { nqp::unbox_u($t) }
sub decont_u($t) { nqp::decont_u($t) }
sub unbox_n($t) { nqp::unbox_n($t) }
sub decont_n($t) { nqp::decont_n($t) }
sub unbox_s($t) { nqp::unbox_s($t) }
sub decont_s($t) { nqp::decont_s($t) }
my %subs := nqp::hash('unbox_i', &unbox_i, 'decont_i', &decont_i, 'unbox_u', &unbox_u,
    'decont_u', &decont_u, 'unbox_n', &unbox_n, 'decont_n', &decont_n, 'unbox_s', &unbox_s,
    'decont_s', &decont_s);
my $code := %subs{$op};
my int $died := 0; my int $returned := 0; my str $message := 'none'; my str $last := 'none';
my int $index := 0;
while $index < 200000 {
    try {
        $last := ~$code($thing);
        $returned++;
        CATCH { $died++; $message := nqp::getmessage($!) }
    }
    $index++;
}
say("$op of a " ~ ($concrete ?? 'boxed value' !! 'type object') ~ ": died $died, returned $returned, last result $last, last message [$message]");
