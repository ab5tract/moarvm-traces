# KB3, the check ruled in for change_type, from Raku without nqp:: ops:
# Metamodel::Primitives makes the two types (create_type, compose_type with
# an attribute protocol written out here) and reblesses; Attribute objects
# that belong to no class read and write the slots. The class key KBShared
# has an object attribute '$!a' in the object's type and an int attribute
# '$!a' in the mixin type (KB3_REBLESS=object-as-int), or the other way
# round with 0x4141414141 in it (int-as-object), or an object attribute in
# both (control).
class KBShared { }
class KBExtra { }
class KBHandMadeHOW {
    method find_method(Mu $type, $name, *%named) { Mu.^find_method($name) }
    method name(Mu $type) { 'KBHandMade' }
}
my $which = %*ENV<KB3_REBLESS>;
my $object_kind := $which eq 'int-as-object' ?? int !! Mu;
my $mixin_kind  := $which eq 'object-as-int' ?? int !! Mu;
sub attribute_description($name, Mu $kind) {
    $kind.^name eq 'int' ?? { name => $name, type => int } !! { name => $name }
}
my $object_type := Metamodel::Primitives.create_type(KBHandMadeHOW.new, 'P6opaque');
Metamodel::Primitives.configure_type_checking($object_type, [Mu, Any]);
Metamodel::Primitives.compose_type($object_type, { attribute => [
    [KBShared, [attribute_description('$!a', $object_kind),], []],
] });
my $mixin_type := Metamodel::Primitives.create_type(KBHandMadeHOW.new, 'P6opaque', :mixin);
Metamodel::Primitives.configure_type_checking($mixin_type, [Mu, Any]);
Metamodel::Primitives.compose_type($mixin_type, { attribute => [
    [KBExtra, [attribute_description('$!extra', Mu),], [KBShared]],
    [KBShared, [attribute_description('$!a', $mixin_kind),], []],
] });
my $object_slot = Attribute.new(:name<$!a>, :type($object_kind), :package(KBShared));
my $mixin_slot  = Attribute.new(:name<$!a>, :type($mixin_kind), :package(KBShared));
my $object := $object_type.CREATE;
$object_slot.set_value($object, $which eq 'int-as-object' ?? 280267669825 !! 'value of a');
say 'before: a=', $object_slot.get_value($object);
try {
    Metamodel::Primitives.rebless($object, $mixin_type);
    CATCH { default { say 'rebless refused: ', .message; say 'the object is as it was: a=', $object_slot.get_value($object); say 'end'; exit 0 } }
}
say 'reblessed';
if $which eq 'object-as-int' {
    say 'after: a read as an integer is ', ($mixin_slot.get_value($object) == 0 ?? '0' !! 'not 0: the address of the string object');
}
elsif $which eq 'int-as-object' {
    say 'after: a read as an object; asking it for its type name';
    say 'type: ', $mixin_slot.get_value($object).^name;
}
else {
    say 'after: a=', $mixin_slot.get_value($object);
}
say 'end';
