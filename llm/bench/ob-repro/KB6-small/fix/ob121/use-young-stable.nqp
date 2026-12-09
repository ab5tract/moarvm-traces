# KB6 OB121, STables: a program makes KB6RA's context by hand (its handle,
# KB6_SC_HANDLE, from print-handle.nqp; KB6RA itself is not loaded) and
# gives it the STables of fresh type objects (nqp::scsetobj of a new type
# also pushes its STable), enough of them to fill every STable slot
# KB6RA's own context has; then it loads KB6RSB, which repossesses one of
# them. KB6_WHEN as in use-young-object.nqp: young (made after a collection,
# right before the load), or old (two forced collections first). What an
# old STable's load does next is not the question here: the hand-made
# context holds none of KB6RA's objects, and a reader that reaches for one
# is refused by the demand.
my $when := nqp::atkey(nqp::getenvhash(), 'KB6_WHEN');
my $handle := nqp::atkey(nqp::getenvhash(), 'KB6_SC_HANDLE');
my $count := 64;
if $when eq 'young' { nqp::force_gc() }
my $context := nqp::createsc($handle);
my $i := 0;
while $i < $count {
    my $type := nqp::newtype(nqp::knowhow().new_type(:name('KB6RFresh' ~ $i)).HOW, 'P6opaque');
    nqp::scsetobj($context, $i, $type);
    $i++;
}
if $when ne 'young' {
    nqp::force_gc();
    nqp::force_gc();
}
say('stables in the hand-made context: ' ~ $count);
my $outcome := 'loaded';
{
    nqp::loadbytecode('KB6RSB.moarvm');
    CATCH { $outcome := 'refused: ' ~ ~$! }
}
say('load of KB6RSB: ' ~ $outcome);
