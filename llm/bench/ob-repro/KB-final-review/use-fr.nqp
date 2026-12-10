# Final review probe: an exception thrown inside the serialization reader is
# allocated in the old generation (allocate_in_gen2 is raised) and its origin
# is stored without a write barrier. Catch it, let the origin frame die, run
# nursery collections, then walk the backtrace.
use KBP2A;
nqp::loadbytecode('FRLazyLoaded.moarvm');
my $lazy := nqp::atkey(KBP2Registry.WHO, 'lazy');
my %env := nqp::getenvhash();
my $method := nqp::existskey(%env, 'FR_METHOD') ?? nqp::atkey(%env, 'FR_METHOD') !! 'box';
my int $rounds := nqp::existskey(%env, 'FR_ROUNDS') ?? +nqp::atkey(%env, 'FR_ROUNDS') !! 400000;
my $ex;
try {
    say($method ~ ': ' ~ $lazy."$method"());
    CATCH { $ex := $!; say('caught: ' ~ nqp::substr(~$!, 0, 60)); }
}
if nqp::existskey(%env, 'FR_SECOND') {
    # The same method again: its wval now finds what the failed read left.
    try {
        say('second ' ~ $method ~ ': ' ~ $lazy."$method"());
        CATCH { say('second: caught: ' ~ nqp::substr(~$!, 0, 70)); }
    }
}
my int $round := 0;
my @keep;
while $round < $rounds {
    my $junk := nqp::list($round, $round, $round, $round);
    nqp::bindpos(@keep, $round % 64, $junk);
    $round := $round + 1;
}
say('rounds of allocation: ' ~ $rounds);
if nqp::isconcrete($ex) && !nqp::existskey(%env, 'FR_NO_BACKTRACE') {
    my $strings := nqp::backtracestrings($ex);
    say('backtrace frames: ' ~ nqp::elems($strings));
    for $strings { say('  ' ~ $_) }
}
else { say(nqp::isconcrete($ex) ?? 'backtrace not asked for' !! 'no exception') }
