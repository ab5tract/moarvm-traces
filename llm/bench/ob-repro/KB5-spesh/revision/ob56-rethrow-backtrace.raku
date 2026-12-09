# Revision probe (KB5 Step 0, after the review, C1): what today's marking of
# the origin chain gives to the backtrace of an exception that is rethrown on
# another thread by await. "first catch" is nqp::backtracestrings taken in a
# CATCH on the throwing thread while every frame of the chain is live (the
# whole chain, whatever is marked); "after await" is the same exception's
# backtrace taken on the awaiting thread after the start block's frames have
# exited (it can name an exited frame's caller only if that frame was marked
# before it exited). Under Q1 (b) the rethrow by await walks nothing, so the
# second list can differ from today's only in frames the first throw did not
# mark.
use nqp;
sub inner()  { die "boom" }
sub middle() { inner() }
sub outer()  { middle() }
sub frames(Mu $exception) {
    nqp::hllize(nqp::backtracestrings(nqp::getattr(nqp::decont($exception), Exception, '$!ex')))
        .map({ .lines.head.trim }).grep(*.chars)
}
my @first;
my $promise = start {
    {
        CATCH { default { @first = frames($_); .rethrow } }
        outer();
    }
}
try await $promise;
my $caught = $!;
my $original = $caught;   # await mixes X::Await::Died into the same exception
say "await gave: ", $caught.^name;
my @after = frames($original);
say "first catch, frames: ", @first.elems;
say "after await, frames: ", @after.elems;
say "the same list: ", (@first.join("\n") eq @after.join("\n"));
for ^max(@first.elems, @after.elems) -> $i { say "differs at $i: first {@first[$i] // "-"} / after {@after[$i] // "-"}" if (@first[$i] // "") ne (@after[$i] // "") }
say "after await: $_" for @after;
# The same with no CATCH on the throwing thread: the only handler there is
# the one of start itself (Rakudo's, an INVOKE handler).
my $promise2 = start { outer() };
try await $promise2;
my $caught2 = $!;
my $original2 = $caught2;
my @after2 = frames($original2);
say "no CATCH of ours, after await, frames: ", @after2.elems;
say "names inner, middle, outer present: ", (so @after2.first(*.contains('inner'))), " ", (so @after2.first(*.contains('middle'))), " ", (so @after2.first(*.contains('outer')));
