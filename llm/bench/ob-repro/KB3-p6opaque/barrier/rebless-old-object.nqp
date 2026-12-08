# KB3, row 12 of the P6opaque table: allocate_replaced_body copies the
# object's body, pointers included, into a new block and makes no write
# barrier call ("XXX Need more care here, as may have to re-barrier
# pointers"). This program is the case that comment worries about: an
# object of the old generation that holds pointers to young objects gets a
# replaced body, and young-generation collections follow.
#   - the object survives two full collections, which puts it in the old
#     generation;
#   - strings made at run time are bound to its attributes (the binds call
#     the write barrier, which notes the object as one that points to the
#     young generation);
#   - a role with one more attribute is mixed in: the body is copied;
#   - 400,000 short-lived strings are made, so that the young generation is
#     collected several times without a full collection being asked for;
#   - the attributes are read.
# Should the collector not find the pointers in the copied body, it would
# not update them when the strings move, and the reads would give something
# else or the process would fail.
class KBBarrierBase {
    has $!first;
    has $!second;
    method fill($first, $second) { $!first := $first; $!second := $second; self }
    method show() { 'first=' ~ $!first ~ ' second=' ~ $!second }
}
role KBBarrierExtra {
    has $!extra;
    method fill_extra($extra) { $!extra := $extra; self }
    method show_extra() { 'extra=' ~ $!extra }
}
sub made_at_run_time($stem, $number) { nqp::join(' ', nqp::list_s($stem, 'number', ~$number)) }
my $object := KBBarrierBase.new;
nqp::force_gc();
nqp::force_gc();
$object.fill(made_at_run_time('first', 1), made_at_run_time('second', 2));
say('before the mixin: ' ~ $object.show);
$object.HOW.mixin($object, KBBarrierExtra);
$object.fill_extra(made_at_run_time('extra', 3));
my $round := 0;
my $kept;
while $round < 400000 {
    $kept := made_at_run_time('short-lived', $round);
    $round++;
}
say('after the mixin and 400,000 strings: ' ~ $object.show ~ ' ' ~ $object.show_extra);
nqp::force_gc();
say('after a full collection: ' ~ $object.show ~ ' ' ~ $object.show_extra);
say('end');
