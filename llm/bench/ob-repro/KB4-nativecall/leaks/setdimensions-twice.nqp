# KB4, OB57 (MultiDimArray item): set_dimensions (MultiDimArray.c:700)
# MVM_calloc's the storage before an atomic compare-and-set; when the CAS
# fails (a second setdimensions on the same array) the fresh block is leaked,
# not freed before the throw. Under LeakSanitizer the block is reported even
# with --full-cleanup. Reachable from nqp (nqp::setdimensions twice) and from
# Raku (a shaped array given dimensions twice).
class H { }
native kb_i is repr('P6int') { }
nqp::composetype(kb_i, nqp::hash('integer', nqp::hash('bits', 64, 'unsigned', 0)));
my $t := H.HOW.new_type(:name('KBMD'), :repr('MultiDimArray'));
nqp::composetype($t, nqp::hash('array', nqp::hash('dimensions', 1, 'type', kb_i)));
my $a := nqp::create($t);
nqp::setdimensions($a, nqp::list_i(3));
try { nqp::setdimensions($a, nqp::list_i(4)); CATCH { say('second setdimensions threw: ' ~ ~$!) } }
say('done');
