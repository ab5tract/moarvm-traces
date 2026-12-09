# KB6 OB121: repossesses an STable of KB6RA: KB6RBox's, whose type check
# cache it sets at compile time. KB6RA is loaded at BEGIN time only, so
# that a load of this unit does not load KB6RA: a program can make
# KB6RA's context by hand before it loads this unit.
BEGIN {
    nqp::loadbytecode('KB6RA.moarvm');
    my $box_type := nqp::gethllsym('kb6r', 'KB6RBox');
    nqp::settypecache($box_type, [$box_type]);
}
