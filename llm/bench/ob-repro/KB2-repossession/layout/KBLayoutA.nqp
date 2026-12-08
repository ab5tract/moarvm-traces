# KB2: a class (P6opaque) whose attributes the compilation takes from its
# environment: their number (KB2_SLOTS), the names' stem (KB2_SLOT_STEM,
# "slot" unless given: '$!slot0', '$!slot1', ...) and their type
# (KB2_SLOT_TYPE: "obj" unless given, or "int64" or "num64", two native
# types of one width). The file's text is the same for every choice (see
# width/KBWidthA.nqp). The class is made through its meta-object in a BEGIN
# block and kept in KBLayoutHolder's stash.
native kb_slot_int64 is repr('P6int') { }
native kb_slot_num64 is repr('P6num') { }
class KBLayoutHolder { has $!sample; }
BEGIN {
    nqp::composetype(kb_slot_int64, nqp::hash('integer', nqp::hash('bits', 64, 'unsigned', 0)));
    nqp::composetype(kb_slot_num64, nqp::hash('float', nqp::hash('bits', 64)));
    my %environment := nqp::getenvhash();
    my $slots     := +nqp::atkey(%environment, 'KB2_SLOTS');
    my $stem      := nqp::existskey(%environment, 'KB2_SLOT_STEM') ?? nqp::atkey(%environment, 'KB2_SLOT_STEM') !! 'slot';
    my $slot_type := nqp::existskey(%environment, 'KB2_SLOT_TYPE') ?? nqp::atkey(%environment, 'KB2_SLOT_TYPE') !! 'obj';
    my $attribute_type := nqp::atpos(KBLayoutHolder.HOW.attributes(KBLayoutHolder, :local), 0).WHAT;
    my $type := KBLayoutHolder.HOW.new_type(:name('KBLayout'));
    my $slot := 0;
    while $slot < $slots {
        my $name := '$!' ~ $stem ~ $slot;
        $type.HOW.add_attribute($type,
            $slot_type eq 'int64' ?? $attribute_type.new(:name($name), :type(kb_slot_int64))
         !! $slot_type eq 'num64' ?? $attribute_type.new(:name($name), :type(kb_slot_num64))
         !!                          $attribute_type.new(:name($name)));
        $slot++;
    }
    $type.HOW.add_parent($type, NQPMu);
    $type.HOW.compose($type);
    nqp::bindkey(KBLayoutHolder.WHO, 'KBLayout', $type);
}
