# Final review probe: KBP2LazyB.nqp's integer type, read lazily, but the
# method that first needs it has a heap frame (it takes a closure first),
# so that the frame current at the throw inside the reader is a young heap
# frame.
use KBP2A;
native fr_lazy_int is repr('P6int') { }
BEGIN { nqp::composetype(fr_lazy_int, nqp::hash('integer', nqp::hash('bits', 16))); }
class FRLazy {
    method box() {
        my $held := 'held';
        my $closure := sub () { $held };
        nqp::unbox_i(nqp::box_i(5, fr_lazy_int)) + nqp::chars($closure())
    }
    # The same without a closure: the frame is on the call stack until the
    # throw forces it to the heap.
    method box_stack() { nqp::unbox_i(nqp::box_i(5, fr_lazy_int)) + 4 }
}
nqp::bindkey(KBP2Registry.WHO, 'lazy', FRLazy);
