# Re-review of the revised KB4 proposal, P7 rule 4 ("refused: a value whose
# type is not the member's declared type, by STable"). Is CArray[T] one type?
# Compares the declared type of an `HAS int32 @.a[4] is CArray` member with
# CArray[int32] written elsewhere: in the same file, and in a module
# precompiled into a temporary directory (made by this program). Sigilless
# names throughout: =:= on a $-variable compares its Scalar container. And the type of the
# array Rakudo's construction binds (op 900). Plain Raku, no bind by the
# program (a struct made with an HAS array can abort at a collection, C1).
#   sh probe.sh kb5-zz rr-carray-type-identity.raku
use NativeCall;
use MONKEY-SEE-NO-EVAL;
class Local is repr('CStruct') {
    has int32 $.x;
    HAS int32 @.a[4] is CArray;
    method bind-a(\value) { @!a := value }
}
my \declared = Local.^attributes.first(*.name eq '@!a').type;
say "same file: declared =:= CArray[int32]: ", declared =:= CArray[int32],
    "; CArray[int32] =:= CArray[int32]: ", CArray[int32] =:= CArray[int32];
my \initializer_value = Local.^attributes.first(*.name eq '@!a').container_initializer.();
say "the value construction binds (the container initializer's): ", initializer_value.^name,
    "; its type =:= the declared type: ", initializer_value.WHAT =:= declared,
    "; =:= CArray[int32]: ", initializer_value.WHAT =:= CArray[int32];
say "declared and CArray[int32]: names ", declared.^name, " / ", CArray[int32].^name,
    "; ~~ each other: ", declared ~~ CArray[int32], " / ", CArray[int32] ~~ declared;
my $directory = $*TMPDIR.add("rr-carray-identity-$*PID");
$directory.mkdir;
$directory.add('RRMod.rakumod').spurt: q:to/MODULE/;
    use NativeCall;
    unit module RRMod;
    class ModStruct is repr('CStruct') is export {
        has int32 $.x;
        HAS int32 @.a[4] is CArray;
        method bind-a(\value) { @!a := value }
    }
    sub module-array-type() is export { CArray[int32] }
    MODULE
my (\module_struct, \module_type) = EVAL qq:to/CODE/;
    use lib '{$directory}';
    use RRMod;
    (ModStruct, module-array-type())
    CODE
my \module_declared = module_struct.^attributes.first(*.name eq '@!a').type;
say "module: its declared =:= its CArray[int32]: ", module_declared =:= module_type;
say "module's declared =:= this file's CArray[int32]: ", module_declared =:= CArray[int32];
say "module's CArray[int32] =:= this file's: ", module_type =:= CArray[int32];
say "the module's container initializer value =:= its declared type: ",
    module_struct.^attributes.first(*.name eq '@!a').container_initializer.().WHAT =:= module_declared;
$directory.add('RRMod.rakumod').unlink;
run 'rm', '-rf', ~$directory;
