# KB4, OB34 (from Raku, no nqp:: ops): a variadic unsigned argument narrower
# than 64 bits is read with the signed getter, so 255 in a uint8 box arrives
# as 18446744073709551615. The box is made by a nativecast of one byte to an
# unsigned 8-bit P6int type (which is not an Int, so Rakudo's dispatcher does
# not unbox it, and it reaches determine_type_from_arg as an object).
use NativeCall;
my native OwnUnsigned8 is repr('P6int') is Any is nativesize(8) is unsigned { }
my native OwnSigned8 is repr('P6int') is Any is nativesize(8) { }
sub snprintf(CArray[uint8], size_t, Str, **@variadic) returns int32 is native { * }
my $buffer := CArray[uint8].allocate(64);
sub text(int $length) { (^$length).map({ $buffer[$_].chr }).join }
my $one_byte = CArray[uint8].new(255);
my $unsigned_box := nativecast(OwnUnsigned8, $one_byte);
my $signed_box := nativecast(OwnSigned8, $one_byte);
say 'unsigned box is a ', $unsigned_box.^name, ', Int: ', $unsigned_box ~~ Int;
say 'snprintf("%lu", <uint8 box of 255>): ', text(snprintf($buffer, 64, '%lu', $unsigned_box));
say 'snprintf("%ld", <int8 box of 0xFF>): ', text(snprintf($buffer, 64, '%ld', $signed_box));
my uint8 $variable = 255;
say 'snprintf("%lu", <uint8 variable 255>): ', text(snprintf($buffer, 64, '%lu', $variable));
