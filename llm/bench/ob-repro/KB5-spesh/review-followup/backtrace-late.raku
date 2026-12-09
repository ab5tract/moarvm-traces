sub inner-die($n) { die "boom $n" }
sub middle-die($n) { inner-die($n) }
sub outer-die($n) { middle-die($n) }
my $e;
for ^20000 { $e = do { try outer-die($_); $! } }
say $e.backtrace.list.map({ .subname ~ ':' ~ .line }).head(6).join(' ');
for ^20000 { $e = do { try outer-die($_); $! }; $e.backtrace.full if $_ == 19999 }
say $e.backtrace.list.map({ .subname ~ ':' ~ .line }).head(6).join(' ');
