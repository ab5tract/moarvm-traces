# Re-review of the revised KB4 proposal, P7 rule 5 and OB101 ("harmless under
# P7, a view is made again; a cost, not a fault"): a view of an inlined
# struct member is the only owner of what is bound through it to a pointer
# member. MVM_nativecall_refresh (run on every struct argument after a native
# call, and by NativeCall's `refresh`) drops the cached view of an inlined
# struct member always (nativecall.c 965-996 compares the member's address
# with the child's object body). The array bound through the view is then
# unreachable, the collector frees its storage, and the struct still points
# at it. Today this is the CStruct-in-CStruct case before any bind (the get
# answers a view); under P7 every inlined struct-kind member is such a view.
# Plain Raku. RR_CASE=norefresh is the control without the refresh.
#   sh probe.sh kb5-zz rr-view-refresh-owner.raku [RR_CASE=norefresh]
#   ASAN_OPTIONS=detect_leaks=0 PROBE_RAKUDO_BIN=<MoarVM>/.superpowers/pb/kba-zz/bin/rakudo-m \
#       sh probe.sh kb5-a4 rr-view-refresh-owner.raku
use NativeCall;
class Inner is repr('CStruct') {
    has CArray[int32] $.arr;
    method set-arr(\value) { $!arr := value }
}
class Outer is repr('CStruct') {
    has int64 $.h;
    HAS Inner $.inner;
}
# The view and the array are touched only inside subs, so no register of the
# mainline keeps them alive.
sub bind-through-view($outer) { $outer.inner.set-arr(CArray[int32].new(11, 22, 33, 44)); Nil }
sub read-through-view($outer) { (^4).map({ $outer.inner.arr[$_] }).join(',') }
# 20,000 structs, each with an array bound through the view and then the
# view dropped by refresh; then other arrays are made, and every struct is
# read back through a new view.
my @outers;
for ^20_000 {
    my $outer = Outer.new;
    bind-through-view($outer);
    refresh($outer) unless (%*ENV<RR_CASE> // '') eq 'norefresh';
    @outers.push($outer);
}
say "case: ", %*ENV<RR_CASE> // 'refresh';
say "first struct before the churn: inner.arr[0..3] = ", read-through-view(@outers[0]);
for ^3 { my @kept = (^300_000).map({ CArray[int32].new(99, 98, 97, 96) }).eager; }
my $wrong = @outers.grep({ read-through-view($_) ne '11,22,33,44' }).elems;
say "structs whose inner.arr no longer reads 11,22,33,44: $wrong of 20000; the first reads ", read-through-view(@outers[0]);
