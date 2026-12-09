# KB6 OB121: prints the handle of KB6RA's serialization context.
use KB6RA;
say(nqp::scgethandle(nqp::getobjsc(nqp::atkey(KB6RRegistry.WHO, 'box'))));
