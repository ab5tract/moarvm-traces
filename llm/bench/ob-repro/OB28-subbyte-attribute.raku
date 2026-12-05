# OB28 from Raku: a native type of 4 bits as an attribute type.
my native nibble is repr('P6int') is Int is nativesize(4) { }
class Pair4 { has nibble $.nibble is rw; has int8 $.byte is rw; }
my $pair = Pair4.new;
$pair.byte = 85;
$pair.nibble = 7;
say '1. bound byte to 85, then nibble to 7: byte reads ', $pair.byte, ' (85 expected)';
