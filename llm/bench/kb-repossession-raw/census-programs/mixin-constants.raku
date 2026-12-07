use KB2Mixin;
say KB2-TAGGED-INT + 1, ' ', KB2-TAGGED-INT.tag, ' ', KB2-TAGGED-STR.tag;
my $again = 7 but KB2Tagged;
$again.tag = 'runtime';
say $again.tag;
