my @numbers;
my %squares;
my int $index := 0;
while $index < 2000 {
    nqp::push(@numbers, $index * 2);
    %squares{~$index} := $index * $index;
    $index := $index + 1;
}
class Counter {
    has $!count;
    method bump() { $!count := ($!count // 0) + 1; $!count }
}
my $counter := Counter.new;
my $total := 0;
for @numbers { $total := $total + $_; $counter.bump }
say("total $total, bumped " ~ $counter.bump ~ ", squares " ~ nqp::elems(%squares) ~ ", last " ~ %squares<1999>);
say(nqp::join(",", nqp::split(" ", "a b c")));
