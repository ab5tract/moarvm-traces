# Cost program for OB56's fix (kb-spesh-proposal.md, P9): 200,000 die/CATCH
# pairs, each a new exception thrown at a depth of 8 calls (run_handler's
# walk over the origin's callers is the path the fix changes), and 200,000
# rethrows of one exception object. Prints two counts.
sub thrower(int $depth) { $depth ?? thrower($depth - 1) !! die "x" }
my int $caught = 0;
for ^200_000 { thrower(8); CATCH { default { $caught++ } } }
try die "once";
my $exception = $!;
my int $rethrown = 0;
for ^200_000 { $exception.rethrow; CATCH { default { $rethrown++ } } }
say "$caught $rethrown";
