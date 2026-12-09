# I2 of the review, widened: an object made of a struct type that is not
# composed (a class stubbed with {...}, in a BEGIN block before its
# definition). CStruct's initialize (CStruct.c 426) reads struct_size from
# REPR data that is not there; CPPStruct's and CUnion's are the same code.
use NativeCall;
class Stubbed is repr('CStruct') is Any { ... }
BEGIN {
    say "making an object of the stubbed struct type";
    my $made = Stubbed.new;
    say "made: ", $made.defined;
}
class Stubbed is repr('CStruct') is Any { has int32 $.a }
