# A P6opaque with one flattened P6bigint attribute: write a big value into
# it PROBE_TIMES times; each write after the first overwrites an mp_int.
# PROBE_KIND chooses the writer of P6bigint that P6opaque's bind_attribute
# reaches (default int):
#   int     nqp::bindattr_i of 2**32 + i                     set_int
#   uint    nqp::bindattr_u of 2**32 + i                     set_uint
#   copy    nqp::bindattr of one boxed 2**32 (an object)     copy_to
#   shrink  nqp::bindattr_i of 2**32 + i, then of i          set_int, the
#           small value written over the big one
class BigStore is repr('P6bigint') { }
class Holder { has BigStore $!big; }
my int $times := +(nqp::getenvhash()<PROBE_TIMES> // 1000);
my str $kind := nqp::getenvhash()<PROBE_KIND> // 'int';
my $holder := nqp::create(Holder);
my $boxed_big := nqp::box_i(4294967296, BigStore);
my int $i := 0;
while $i < $times {
    if $kind eq 'int' {
        nqp::bindattr_i($holder, Holder, '$!big', 4294967296 + $i);
    }
    elsif $kind eq 'uint' {
        my uint $unsigned_value := 4294967296 + $i;
        nqp::bindattr_u($holder, Holder, '$!big', $unsigned_value);
    }
    elsif $kind eq 'copy' {
        nqp::bindattr($holder, Holder, '$!big', $boxed_big);
    }
    elsif $kind eq 'shrink' {
        nqp::bindattr_i($holder, Holder, '$!big', 4294967296 + $i);
        nqp::bindattr_i($holder, Holder, '$!big', $i);
    }
    else {
        nqp::die("PROBE_KIND $kind: not int, uint, copy or shrink");
    }
    $i++;
}
say(nqp::getattr_i($holder, Holder, '$!big'));
