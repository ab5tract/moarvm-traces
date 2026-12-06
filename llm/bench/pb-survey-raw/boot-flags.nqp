# Composes each boot type to what it already is and nothing else: the
# instrumented build logs the flags the STable had before the compose.
my $int8 := nqp::newtype(nqp::null(), 'P6int');
nqp::composetype($int8, nqp::hash('integer', nqp::hash('bits', 64)));
nqp::composetype(nqp::bootint(), nqp::hash('integer', nqp::hash('bits', 64)));
nqp::composetype(nqp::bootnum(), nqp::hash('float', nqp::hash('bits', 64)));
nqp::composetype(nqp::bootarray(), nqp::hash('array', nqp::hash('type', NQPMu)));
nqp::composetype(nqp::bootintarray(), nqp::hash('array', nqp::hash('type', int)));
nqp::composetype(nqp::bootnumarray(), nqp::hash('array', nqp::hash('type', num)));
nqp::composetype(nqp::bootstrarray(), nqp::hash('array', nqp::hash('type', str)));
nqp::composetype(nqp::what(nqp::list()), nqp::hash('array', nqp::hash('type', NQPMu)));
nqp::composetype(int, nqp::hash('integer', nqp::hash('bits', 64)));
nqp::composetype(num, nqp::hash('float', nqp::hash('bits', 64)));
say('done');
