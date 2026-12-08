# KB2, review finding M4: a repossession that makes a type check cache
# shorter and not empty. KBWidthA gives its integer type a cache of two
# entries (the type, NQPMu); KBWidthB.moarvm, compiled against the same
# widths, repossesses the type with a cache of one (the type). nqp::istype
# is asked of a box of the type before the load, after it, and after a
# collection: the type itself (in both caches), NQPMu (in the first only)
# and the num type (in neither). The type's mode flags make the cache the
# whole answer, so a type that is not in it is 0.
use KBWidthA;
my $box := nqp::box_i(7, kb_int);
sub show($label) {
    say($label ~ ': istype kb_int ' ~ nqp::istype($box, kb_int) ~ ', NQPMu ' ~ nqp::istype($box, NQPMu)
        ~ ', kb_num ' ~ nqp::istype($box, kb_num) ~ '; box=' ~ nqp::unbox_i($box));
}
show('before');
nqp::loadbytecode('KBWidthB.moarvm');
show('after ');
nqp::force_gc();
show('after a collection');
say('end');
