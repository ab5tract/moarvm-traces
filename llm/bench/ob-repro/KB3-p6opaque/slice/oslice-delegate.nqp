# KB3, OB22 (row 13 of the P6opaque table): nqp::slice of a P6opaque object
# whose positional delegate is a VMArray. The op allocates the result from
# the source's type, a P6opaque; P6opaque's slice hands that object to the
# delegate's slice, which treats its body as an array's and its REPR data as
# an array type's. (The probe of ob-fixes Task 7, with explicit names.)
class KBSliceHolder {
    has @!list is positional_delegate;
    method fill() { @!list := nqp::list('a', 'b', 'c', 'd'); self }
}
my $holder := KBSliceHolder.new.fill;
say('elems through the delegate: ' ~ nqp::elems($holder));
say('atpos 1 through the delegate: ' ~ nqp::atpos($holder, 1));
my $outcome;
try {
    my $sliced := nqp::slice($holder, 1, 2);
    $outcome := 'returned an object of REPR ' ~ nqp::reprname($sliced) ~ ', type ' ~ $sliced.HOW.name($sliced);
    CATCH { $outcome := 'refused: ' ~ nqp::getmessage($!); }
}
say('slice 1..2: ' ~ $outcome);
say('the delegate afterwards: elems ' ~ nqp::elems($holder) ~ ', atpos 1 ' ~ nqp::atpos($holder, 1));
nqp::force_gc();
say('after a full collection: elems ' ~ nqp::elems($holder));
say('end');
