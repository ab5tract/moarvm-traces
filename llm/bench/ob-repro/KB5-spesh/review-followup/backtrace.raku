# Backtraces of the single-thread cases Q1 (b) kept (only the throw that
# sets the origin walks): the backtrace is read after the throwing frames
# have returned, so it shows only if the first throw marked the chain.
use nqp;
sub inner-die($n) { die "boom $n" }
sub middle-die($n) { inner-die($n) }
sub outer-die($n) { middle-die($n) }
sub inner-adhoc() { my $h := nqp::hash(); nqp::atpos($h, 0) }   # VM ad hoc throw
sub middle-adhoc() { inner-adhoc() }
sub catch-rethrow() { CATCH { default { .rethrow } }; outer-die(2) }
sub wrap-rethrow() { catch-rethrow() }
sub thrower-again($e) { $e.throw }


sub frames($e) { $e.backtrace.list.grep(*.subname.starts-with(any <inner middle outer catch wrap thrower>)).map({ .subname ~ ':' ~ .line }).join(' ') }

my $first = do { try outer-die(1); $! };
say 'die:     ', frames($first);
my $adhoc = do { try middle-adhoc(); $! };
say 'adhoc:   ', frames($adhoc), ' | ', $adhoc.message;
my $re = do { try wrap-rethrow(); $! };
say 'rethrow: ', frames($re);
my $again = do { try thrower-again($first); $! };
say 'again:   ', frames($again), ' (same object: ', $again === $first, ')';
# Many first throws in a loop, to cross several collections.
my $ok = 0;
for ^20000 { my $e = do { try outer-die($_); $! }; $ok++ if frames($e) eq 'inner-die:5 middle-die:6 outer-die:7' }
say "loop:    $ok of 20000";
