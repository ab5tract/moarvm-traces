# KB4, OB57 (MultiDimArray item): allocate (MultiDimArray.c:62) MVM_calloc's
# body->dimensions, and clone's copy_to (MultiDimArray.c:701) overwrites
# body->dimensions with a fresh MVM_malloc without freeing the one allocate
# made: the allocate'd block is leaked. Under LeakSanitizer the block is
# reported even with --full-cleanup. Reachable from nqp (nqp::clone) and from
# Raku (cloning a shaped array).
class H { }
native kb_i is repr('P6int') { }
nqp::composetype(kb_i, nqp::hash('integer', nqp::hash('bits', 64, 'unsigned', 0)));
my $t := H.HOW.new_type(:name('KBMD'), :repr('MultiDimArray'));
nqp::composetype($t, nqp::hash('array', nqp::hash('dimensions', 2, 'type', kb_i)));
my $a := nqp::create($t);
nqp::setdimensions($a, nqp::list_i(2, 2));
nqp::bindposnd_i($a, nqp::list_i(0, 0), 10);
my $b := nqp::clone($a);
say('cloned, b(0,0)=' ~ nqp::atposnd_i($b, nqp::list_i(0, 0)));
