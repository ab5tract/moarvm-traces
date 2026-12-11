# P6O-X12: P6bigint's get_uint (P6bigint.c 140-151) returns a negative
# small value as its two's complement, and refuses only a negative big one
# ("Cannot unbox negative bigint into native unsigned integer"). Reached
# here through P6opaque's get_uint and the unbox_u of a box target.
class P6OBigStore is repr('P6bigint') { }
class P6OBigBox { has P6OBigStore $!v is box_target; }
for nqp::list('5', '-1', '-5', '-1180591620717411303424') -> $text {
    try {
        my uint $value := nqp::unbox_u(nqp::fromstr_I($text, P6OBigBox));
        say('unbox_u ' ~ $text ~ ': ' ~ nqp::coerce_us($value));
        CATCH { say('unbox_u ' ~ $text ~ ': caught: ' ~ nqp::getmessage($!)) }
    }
}
say('end');
