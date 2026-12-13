# The finding of po-base.md, "casattr of an empty slot": nqp::casattr on a
# P6opaque object attribute that was never bound returns the slot's content,
# a C NULL, in an object register (reprconv.c MVM_repr_casattr_o returns
# what the REPR's cas left in the old value). Passed to a routine, under the
# blocking specialiser, the argument logger reads through it.
#   LD_LIBRARY_PATH=<prefix>/lib MVM_SPESH_BLOCKING=1 nqp-m casattr-null-witness.nqp
# On po-r-base (2026-12-13) it dies with SIGSEGV under the blocking
# specialiser (MVM_spesh_log_entry, through MVM_frame_dispatch, as gdb showed
# for p6opaque-autoviv.nqp's first form of the case), and with
# MVM_SPESH_DISABLE=1 prints "stored: 0", "not null: 0", "done". The
# "stored: 0" is the second half of the finding: the expected value
# nqp::null() (VMNull) does not match the empty slot, so the new value is
# never stored.
my $cell_type := nqp::newtype(nqp::null(), 'P6opaque');
nqp::composetype($cell_type, nqp::hash('attribute', nqp::list(nqp::list($cell_type, nqp::list(nqp::hash('name', '$!object')), nqp::list()))));
sub look($witness) { nqp::isnull($witness) ?? 0 !! 1 }
my int $not_null := 0;
my int $index := 0;
while $index < 200000 {
    my $cell := nqp::create($cell_type);
    $not_null := $not_null + look(nqp::casattr($cell, $cell_type, '$!object', nqp::null(), nqp::list()));
    $index++;
}
my $cell := nqp::create($cell_type);
nqp::casattr($cell, $cell_type, '$!object', nqp::null(), nqp::list());
say('stored: ' ~ (nqp::attrinited($cell, $cell_type, '$!object') && !nqp::isnull(nqp::getattr($cell, $cell_type, '$!object')) ?? 1 !! 0));
say("not null: $not_null");
say('done');
