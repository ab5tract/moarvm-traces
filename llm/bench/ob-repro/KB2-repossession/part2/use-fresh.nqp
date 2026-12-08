# KB2 part 2: a serialization context that the program makes and nothing
# reads. An object is stored in its slot 3, which gives it four slots, and
# slot 1 is asked for: an empty slot of a context that has no reader. (The
# same demand is what a program makes of a context whose load the reader
# refused: the refusal removes the reader.)
my $context := nqp::createsc('kbp2-a-context-that-was-never-read');
nqp::scsetobj($context, 3, nqp::list());
say('slots: ' ~ nqp::scobjcount($context));
my $filled := nqp::scgetobj($context, 3);
say('slot 3: ' ~ (nqp::isnull($filled) ?? 'null' !! 'the object'));
try {
    my $empty := nqp::scgetobj($context, 1);
    say('slot 1: ' ~ (nqp::isnull($empty) ?? 'null' !! 'an object'));
    CATCH { say('slot 1: caught: ' ~ ~$!); }
}
say('end');
