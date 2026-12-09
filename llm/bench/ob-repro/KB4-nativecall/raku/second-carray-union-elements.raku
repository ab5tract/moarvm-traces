# Second revision of the KB4 proposal, found in passing while reading
# CArray's refresh arm: CArray's compose and bind_pos accept elements of
# kind CUnion and CPPStruct (CArray.c 78-85, 418-429), and at_pos and
# make_wrapper have no case for either (267-356, 249-266). KB4_ELEMENT is
# CUnion or CPPStruct. Plain Raku.
use NativeCall;
class AUnion  is repr('CUnion')    { has int64 $.number }
class AStruct is repr('CPPStruct') { has int64 $.number }
my $element_type = (%*ENV<KB4_ELEMENT> // 'CUnion') eq 'CUnion' ?? AUnion !! AStruct;
my $array = CArray[$element_type].new;
$array[0] = $element_type.new;
say "bound element 0 of a CArray[{$element_type.^name}]";
say "element 0 reads: ", $array[0].defined;
