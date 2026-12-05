# OB34: a native call passes an unsigned long (and an unsigned long long)
# read with the signed getter: MVM_nativecall_unmarshal_ulong and
# MVM_nativecall_unmarshal_ulonglong (src/core/nativecall.c) return
# `(unsigned long)MVM_repr_get_int(tc, value)`. For a box narrower than 64
# bits of an unsigned type the signed getter sign-extends, so a uint8 box
# holding 255 is passed as 18446744073709551615.
#
# The narrow types of the core are unboxed by Rakudo before the call (they
# are Int), and a declared parameter of an unsigned type goes through the
# getter of its own width, so this is reached by a variadic argument (which
# MoarVM types as unsigned long when MVMP6int_is_unsigned says so:
# determine_type_from_arg) whose type has the P6int REPR and is not an Int.
# It also means that MVMP6int_is_unsigned's answer changes nothing in what
# is passed on a platform where long has 64 bits.
#
# Run: rakudo-m -I<rakudo>/lib OB34-variadic-unsigned-read-signed.raku
use nqp;
use NativeCall;
my native OwnUnsigned8 is repr('P6int') is Any is nativesize(8) is unsigned { }
my native OwnSigned8 is repr('P6int') is Any is nativesize(8) { }
sub snprintf(CArray[uint8], size_t, Str, **@variadic) returns int32 is native { * }
my $buffer := CArray[uint8].allocate(64);
sub text(int $length) { (^$length).map({ $buffer[$_].chr }).join }
my uint $byte = 255;
my $unsigned_box := nqp::box_u($byte, OwnUnsigned8);
my $signed_box := nqp::box_u($byte, OwnSigned8);
say 'the unsigned box: istype Int ', nqp::istype($unsigned_box, Int), ', unbox_u ', nqp::unbox_u($unsigned_box), ', unbox_i ', nqp::unbox_i($unsigned_box);
say 'snprintf("%lu", <uint8 box of 255>): ', text(snprintf($buffer, 64, '%lu', $unsigned_box));
say 'snprintf("%ld", <uint8 box of 255>): ', text(snprintf($buffer, 64, '%ld', $unsigned_box));
say 'snprintf("%ld", <int8 box of 0xFF>): ', text(snprintf($buffer, 64, '%ld', $signed_box));
my uint8 $variable = 255;
say 'snprintf("%lu", <uint8 variable 255>): ', text(snprintf($buffer, 64, '%lu', $variable));
