# KB2: a class (P6opaque) whose number of attributes the compilation takes
# from its environment (KB2_SLOTS). The file's text is the same for every
# count (see width/KBWidthA.nqp). The class is made through its meta-object
# in a BEGIN block and kept in KBLayoutHolder's stash.
class KBLayoutHolder { has $!sample; }
BEGIN {
    my $slots := +nqp::atkey(nqp::getenvhash(), 'KB2_SLOTS');
    my $attribute_type := nqp::atpos(KBLayoutHolder.HOW.attributes(KBLayoutHolder, :local), 0).WHAT;
    my $type := KBLayoutHolder.HOW.new_type(:name('KBLayout'));
    my $slot := 0;
    while $slot < $slots {
        $type.HOW.add_attribute($type, $attribute_type.new(:name('$!slot' ~ $slot)));
        $slot++;
    }
    $type.HOW.add_parent($type, NQPMu);
    $type.HOW.compose($type);
    nqp::bindkey(KBLayoutHolder.WHO, 'KBLayout', $type);
}
