# A P6opaque with one flattened P6bigint attribute: bind a big native int
# into it N times; each bind after the first overwrites an mp_int.
class BigStore is repr('P6bigint') { }
class Holder { has BigStore $!big; }
my int $times := +(nqp::getenvhash()<PROBE_TIMES> // 1000);
my $holder := nqp::create(Holder);
my int $i := 0;
while $i < $times {
    nqp::bindattr_i($holder, Holder, '$!big', 4294967296 + $i);
    $i++;
}
say(nqp::getattr_i($holder, Holder, '$!big'));
