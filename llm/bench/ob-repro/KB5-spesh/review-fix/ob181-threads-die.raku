# OB181 probe: four Thread.start threads, each throwing and catching, then finished.
my @threads = (^4).map: { Thread.start({ my $c = 0; for ^5000 { try { die "x" }; $c++ if $! } }) };
.finish for @threads;
say "done";
