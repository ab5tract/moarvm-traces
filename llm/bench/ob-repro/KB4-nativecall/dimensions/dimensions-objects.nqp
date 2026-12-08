# KB4, row 8 of the P6opaque table: CStruct's and CPPStruct's compose read
# the REPR data of the object under an attribute's "dimensions" key as
# P6opaque's (pos_del_slot, at byte 2) whatever the object's REPR is.
# KB4_DIMENSIONS_REPR names the struct REPR; KB4_DIMENSIONS the object:
#   absent      no "dimensions" key
#   list_i      nqp::list_i(3), what Rakudo passes for HAS int32 @.a[3]
#   list        nqp::list(3)
#   delegate    an object of a class with a positional delegate holding (3)
#   opaque      an object of a class without delegate (has an attribute)
#   int-box     a boxed integer 3 of a P6int type
#   num-box     a boxed num of a P6num type
#   hash        nqp::hash()
#   multidim    a one-dimensional MultiDimArray of 3 elements, element 0 is 3
# The struct has one inlined member @!a of a CArray type of 32-bit integers
# and a member $!tail of 32 bits: with three elements inline the size is 16
# and tail is at offset 12; with the dimensions ignored the size is 8.
native kb_int32 is repr('P6int') { }
native kb_num64 is repr('P6num') { }
class KBHolder { has $!sample; }
class KBDelegating { has @!items is positional_delegate; method fill() { nqp::push(@!items, 3); self } }
nqp::composetype(kb_int32, nqp::hash('integer', nqp::hash('bits', 32, 'unsigned', 0)));
nqp::composetype(kb_num64, nqp::hash('float', nqp::hash('bits', 64)));
my $array_type := KBHolder.HOW.new_type(:name('KBInt32Array'), :repr('CArray'));
nqp::composetype($array_type, nqp::hash('array', nqp::hash('type', kb_int32)));
my $struct_repr := nqp::atkey(nqp::getenvhash(), 'KB4_DIMENSIONS_REPR');
my $case := nqp::atkey(nqp::getenvhash(), 'KB4_DIMENSIONS');
my $member := nqp::hash('name', '@!a', 'type', $array_type, 'inlined', 1);
if $case eq 'list_i'      { nqp::bindkey($member, 'dimensions', nqp::list_i(3)) }
elsif $case eq 'list'     { nqp::bindkey($member, 'dimensions', nqp::list(3)) }
elsif $case eq 'delegate' { nqp::bindkey($member, 'dimensions', KBDelegating.new.fill) }
elsif $case eq 'opaque'   { nqp::bindkey($member, 'dimensions', KBHolder.new) }
elsif $case eq 'int-box'  { nqp::bindkey($member, 'dimensions', nqp::box_i(3, kb_int32)) }
elsif $case eq 'num-box'  { nqp::bindkey($member, 'dimensions', nqp::box_n(3e0, kb_num64)) }
elsif $case eq 'hash'     { nqp::bindkey($member, 'dimensions', nqp::hash()) }
elsif $case eq 'multidim' {
    my $multidim_type := KBHolder.HOW.new_type(:name('KBDims'), :repr('MultiDimArray'));
    nqp::composetype($multidim_type, nqp::hash('array', nqp::hash('dimensions', 1, 'type', kb_int32)));
    my $dimensions := nqp::create($multidim_type);
    nqp::setdimensions($dimensions, nqp::list_i(3));
    nqp::bindpos_i($dimensions, 0, 3);
    nqp::bindkey($member, 'dimensions', $dimensions);
}
my $struct := KBHolder.HOW.new_type(:name('KBShaped'), :repr($struct_repr));
try {
    nqp::composetype($struct, nqp::hash('attribute', [[$struct, [$member, nqp::hash('name', '$!tail', 'type', kb_int32)], []]]));
    say($struct_repr ~ ', dimensions ' ~ $case ~ ': composed, size ' ~ nqp::nativecallsizeof($struct) ~ ' (16 with three elements inline, 8 with one)');
    CATCH { say($struct_repr ~ ', dimensions ' ~ $case ~ ': refused: ' ~ ~$!) }
}
