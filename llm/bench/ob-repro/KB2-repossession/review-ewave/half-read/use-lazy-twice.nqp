# Review of the E wave: is OB78 (kb-repossession-part2.md N9) moot after
# E2? KBP2LazyLoaded.moarvm is KBP2LazyB with its integer type's REPR data
# damaged (damage-own.py P6int repr-data, as the row "demand: a REPR's
# throw inside a demand"). The first call of box throws inside the demand
# of the type's STable; E2 removes the reader. The second call asks for the
# same slots again: E1's exception if they were left empty, or what the
# reader left in them (a stubbed type and an STable without REPR data).
use KBP2A;
nqp::loadbytecode('KBP2LazyLoaded.moarvm');
my $lazy := nqp::atkey(KBP2Registry.WHO, 'lazy');
my int $call := 1;
while $call <= 2 {
    try {
        say("box, call $call: " ~ $lazy.box);
        CATCH { say("box, call $call: caught: " ~ nqp::substr(~$!, 0, 100)); }
    }
    $call := $call + 1;
}
say('end');
