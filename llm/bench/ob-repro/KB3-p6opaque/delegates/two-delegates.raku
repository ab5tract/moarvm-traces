# KB3, OB43 from Raku without nqp:: ops: a class made through its
# meta-object with two attributes that are both associative delegates
# (Attribute.new takes the named argument; no trait sets it). The compose
# is refused and the message names the slots -1 and 1.
my $type := Metamodel::ClassHOW.new_type(:name<KBTwoAssociative>);
$type.^add_attribute(Attribute.new(:name<$!first>, :type(Mu), :package($type), :associative_delegate));
$type.^add_attribute(Attribute.new(:name<$!second>, :type(Mu), :package($type), :associative_delegate));
try {
    $type.^compose;
    say 'composed';
    CATCH { default { say 'refused: ', .message } }
}
say 'end';
