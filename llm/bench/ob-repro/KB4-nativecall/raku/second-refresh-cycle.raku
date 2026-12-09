# Second revision of the KB4 proposal (C1, the design of the refresh): the
# CArray arm of MVM_nativecall_refresh calls itself on every element whose
# pointer C did not change (nativecall.c 944-947) and has no guard against
# an object it is already in. An array of arrays that holds itself is such a
# cycle today; with the struct arms corrected (a pointer member compared by
# what the slot holds) every ring of structs is one too, so the corrected
# function needs the guard. KB4_CASE=norefresh is the control. Plain Raku.
use NativeCall;
my $ring = CArray[CArray].new;
$ring[0] = $ring;
say "an array of arrays whose element 0 is the array itself";
refresh($ring) unless (%*ENV<KB4_CASE> // '') eq 'norefresh';
say "survived: ", %*ENV<KB4_CASE> // 'refresh';
