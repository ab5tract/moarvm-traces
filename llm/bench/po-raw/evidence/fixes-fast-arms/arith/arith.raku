# Int + Int, Int - Int and Int * Int, which the specialiser lowers to sp_add_I,
# sp_sub_I and sp_mul_I (Int is the HLL's int box type, so it has an integer
# cache): two small integers with a result in the cache's range (-1 to 14), just
# outside it, in 32 bits, and one that overflows 32 bits into a big integer; a
# big operand on either side or both; a big result that is small again; the
# same object as both operands; a running value that crosses from small to big
# and back. Every pair is computed $rounds times in each of two passes, so that
# the second pass runs every arm in the specialised (and JIT-compiled) code,
# and every result is compared with the first one of its pair: "changed 0".
# The operands come from strings at run time, so nothing is folded.
my int $rounds = (%*ENV<ARITH_ROUNDS> // 3000).Int;

sub arith(Int $left, Int $right) {
    my Int $sum = $left + $right;
    my Int $difference = $left - $right;
    my Int $product = $left * $right;
    "$sum $difference $product"
}

my @pair-texts =
    '0 0', '1 1', '3 4', '7 7', '-1 0', '0 1', '14 0', '14 1', '15 0', '-1 -1', '-2 1', '5 -3',
    '100 23', '-100 23', '12345 -6789', '46340 46340', '46341 46341', '-46341 46341',
    '65536 32767', '65536 32768', '65536 -32768', '65536 65536', '-65536 65536',
    '2147483647 0', '2147483647 1', '2147483647 -1', '2147483646 1', '-2147483648 0',
    '-2147483648 1', '-2147483648 -1', '-2147483647 -1', '2147483647 2147483647',
    '-2147483648 -2147483648', '2147483647 -2147483648', '-2147483648 2147483647',
    '2147483648 0', '2147483648 -1', '2147483648 1', '-2147483649 1', '-2147483649 -1', '1 2147483648',
    '4294967296 1', '4294967296 -4294967296', '4294967296 4294967296', '-4294967296 4294967295',
    '18446744073709551616 1', '1 18446744073709551616', '18446744073709551616 18446744073709551616',
    '18446744073709551616 -18446744073709551616', '18446744073709551616 -18446744073709551615',
    '1180591620717411303424 3', '-1180591620717411303424 1180591620717411303429',
    '1000000000000000000000000000000 1000000000000000000000000000000', '0 1000000000000000000000000000000',
    '-1 1180591620717411303424', '9223372036854775807 1', '-9223372036854775808 -1';

for 1, 2 -> $pass {
    for @pair-texts -> $pair-text {
        my ($left-text, $right-text) = $pair-text.words;
        my Int $left = $left-text.Int;
        my Int $right = $right-text.Int;
        my str $first = arith($left, $right);
        my int $changed = 0;
        my int $round = 0;
        while $round < $rounds {
            $changed = $changed + 1 if arith($left, $right) ne $first;
            $round = $round + 1;
        }
        say "pass $pass: $left-text, $right-text: $first; changed $changed of $rounds";
    }
    # The same object as both operands.
    for '7', '40000', '70000', '2147483647', '-2147483648', '4294967296', '1180591620717411303424' -> $text {
        my Int $both = $text.Int;
        my str $first = arith($both, $both);
        my int $changed = 0;
        my int $round = 0;
        while $round < $rounds {
            $changed = $changed + 1 if arith($both, $both) ne $first;
            $round = $round + 1;
        }
        say "pass $pass: $text twice: $first; changed $changed of $rounds";
    }
}

# A running value: small to big and back, the result written over an operand.
sub running(Int $start, Int $factor, Int $step, int $count) {
    my Int $value = $start;
    my int $index = 0;
    my Int $check = 0;
    while $index < $count {
        $value = $value * $factor;
        $value = $value + $step;
        $value = $value - $index;
        $check = $check + $value;
        $index = $index + 1;
    }
    my Int $down = $value;
    $index = 0;
    while $index < $count {
        $down = $down - $value;
        $down = $down + $step;
        $index = $index + 1;
    }
    "$value $check $down"
}
for 1, 2 -> $pass {
    my str $first = running('1'.Int, '3'.Int, '1'.Int, 60);
    my int $changed = 0;
    for ^$rounds { $changed = $changed + 1 if running('1'.Int, '3'.Int, '1'.Int, 60) ne $first }
    say "pass $pass: running 1 3 1 60: $first; changed $changed of $rounds";
    my str $first-negative = running('-2'.Int, '-5'.Int, '2147483647'.Int, 40);
    $changed = 0;
    for ^$rounds { $changed = $changed + 1 if running('-2'.Int, '-5'.Int, '2147483647'.Int, 40) ne $first-negative }
    say "pass $pass: running -2 -5 2147483647 40: $first-negative; changed $changed of $rounds";
}

# A sum of small integers that stays small for a long time, and one that grows
# out of 32 bits on the way.
my Int $small-sum = 0;
my Int $growing-sum = 0;
my Int $growing-product = 1;
my Int $one = '1'.Int;
my Int $large-step = '100003'.Int;
my Int $three = '3'.Int;
my int $count = 0;
while $count < 200000 {
    $small-sum = $small-sum + $one;
    $small-sum = $small-sum - $one if $count %% 2;
    $growing-sum = $growing-sum + $large-step;
    $growing-product = $growing-product * $three if $count %% 1000;
    $count = $count + 1;
}
say "sums: $small-sum $growing-sum $growing-product";
