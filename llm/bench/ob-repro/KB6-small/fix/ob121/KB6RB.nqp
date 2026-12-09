# KB6 OB121: repossesses an object of KB6RA: the box, whose attribute it
# sets at compile time (the write barrier of the compiling context).
use KB6RA;
BEGIN {
    my $box := nqp::atkey(KB6RRegistry.WHO, 'box');
    nqp::bindattr($box, KB6RBox, '$!value', 'set by KB6RB');
}
