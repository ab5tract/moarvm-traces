# KB3, OB43 (row 1 of the P6opaque table): a class with two delegate
# attributes of one kind is refused by P6opaque's compose, and the message
# names the two slots. For two associative delegates the first number is
# the positional delegate's slot (-1 when the class has none), not the
# first associative delegate's.
# KB3_DELEGATES lists the attributes in order, one letter each:
#   o  an ordinary attribute
#   p  a positional delegate
#   a  an associative delegate
# The class is made through its meta-object at run time, so that the
# program can catch the refusal.
class KBDelegateHolder { has $!sample; }
my $attribute_type := nqp::atpos(KBDelegateHolder.HOW.attributes(KBDelegateHolder, :local), 0).WHAT;
my $letters := nqp::atkey(nqp::getenvhash(), 'KB3_DELEGATES');
my $type := KBDelegateHolder.HOW.new_type(:name('KBDelegating'));
my $slot := 0;
my $slots_described := '';
while $slot < nqp::chars($letters) {
    my $letter := nqp::substr($letters, $slot, 1);
    my $attribute := $attribute_type.new(:name('$!slot' ~ $slot));
    if $letter eq 'p' { $attribute.set_positional_delegate(1); }
    if $letter eq 'a' { $attribute.set_associative_delegate(1); }
    $type.HOW.add_attribute($type, $attribute);
    $slots_described := $slots_described ~ ' slot ' ~ $slot ~ ' '
        ~ ($letter eq 'p' ?? 'positional delegate' !! $letter eq 'a' ?? 'associative delegate' !! 'ordinary') ~ ';';
    $slot++;
}
$type.HOW.add_parent($type, NQPMu);
say('attributes:' ~ $slots_described);
try {
    $type.HOW.compose($type);
    say('composed');
    CATCH { say('refused: ' ~ nqp::getmessage($!)); }
}
