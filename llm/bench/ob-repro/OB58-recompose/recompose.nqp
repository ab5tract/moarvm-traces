# OB58: a second compose with another layout, of a type that has an object,
# for the four REPRs that nqp code can compose by hand. Each second compose
# is tried; the port refuses it for P6int, P6num and VMArray (the ported-bugs
# interlude). Run: LD_LIBRARY_PATH=<prefix>/lib nqp-m recompose.nqp
native kb_r8  is repr('P6int') { }
native kb_r64 is repr('P6int') { }
class KBHolder { has $!sample; }
nqp::composetype(kb_r8,  nqp::hash('integer', nqp::hash('bits', 8,  'unsigned', 0)));
nqp::composetype(kb_r64, nqp::hash('integer', nqp::hash('bits', 64, 'unsigned', 0)));
# CArray
my $carray := KBHolder.HOW.new_type(:name('KBCArr'), :repr('CArray'));
nqp::composetype($carray, nqp::hash('array', nqp::hash('type', kb_r64)));
my $arr := nqp::create($carray);
nqp::bindpos_i($arr, 0, 1); nqp::bindpos_i($arr, 1, 2); nqp::bindpos_i($arr, 2, 3);
say('CArray before: ' ~ nqp::atpos_i($arr, 0) ~ ',' ~ nqp::atpos_i($arr, 1) ~ ',' ~ nqp::atpos_i($arr, 2));
try { nqp::composetype($carray, nqp::hash('array', nqp::hash('type', kb_r8))); say('CArray: composed again with another element type'); CATCH { say('CArray: the second compose is refused: ' ~ ~$!) } }
say('CArray after:  ' ~ nqp::atpos_i($arr, 0) ~ ',' ~ nqp::atpos_i($arr, 1) ~ ',' ~ nqp::atpos_i($arr, 2));
# MultiDimArray
my $multi := KBHolder.HOW.new_type(:name('KBMulti'), :repr('MultiDimArray'));
nqp::composetype($multi, nqp::hash('array', nqp::hash('dimensions', 2, 'type', kb_r8)));
my $m := nqp::create($multi); nqp::setdimensions($m, nqp::list_i(2, 4)); nqp::bindposnd_i($m, nqp::list_i(1, 3), 7);
try { nqp::composetype($multi, nqp::hash('array', nqp::hash('dimensions', 1, 'type', kb_r8))); say('MultiDimArray: composed again with another number of dimensions; the array now has ' ~ nqp::numdimensions($m)); CATCH { say('MultiDimArray: the second compose is refused: ' ~ ~$!) } }
# NativeRef
my $ref := KBHolder.HOW.new_type(:name('KBRef'), :repr('NativeRef'));
nqp::composetype($ref, nqp::hash('nativeref', nqp::hash('type', int, 'refkind', 'lexical')));
try { nqp::composetype($ref, nqp::hash('nativeref', nqp::hash('type', num, 'refkind', 'attribute'))); say('NativeRef: composed again with another primitive and kind'); CATCH { say('NativeRef: the second compose is refused: ' ~ ~$!) } }
# CStruct
my $attribute_type := nqp::atpos(KBHolder.HOW.attributes(KBHolder, :local), 0).WHAT;
my $struct := KBHolder.HOW.new_type(:name('KBStruct'), :repr('CStruct'));
$struct.HOW.add_attribute($struct, $attribute_type.new(:name('$!a'), :type(kb_r64)));
$struct.HOW.add_parent($struct, NQPMu);
$struct.HOW.compose($struct);
my $s := nqp::create($struct); nqp::bindattr_i($s, $struct, '$!a', -1);
say('CStruct before: a=' ~ nqp::getattr_i($s, $struct, '$!a'));
try { nqp::composetype($struct, nqp::hash('attribute', [[$struct, [nqp::hash('name', '$!a', 'type', kb_r8)], []]])); say('CStruct: composed again with a member of another width'); CATCH { say('CStruct: the second compose is refused: ' ~ ~$!) } }
try { say('CStruct after:  a=' ~ nqp::getattr_i($s, $struct, '$!a')); CATCH { say('CStruct after: ' ~ ~$!) } }
