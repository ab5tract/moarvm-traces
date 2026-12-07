native mix_byte is repr('P6int') is nativesize(8) { }
class MixBase { has mix_byte $!a; has mix_byte $!b; has mix_byte $!c; has mix_byte $!d; has $!obj;
  method fill() { nqp::bindattr_i(self, MixBase, '$!a', 1); nqp::bindattr_i(self, MixBase, '$!b', 2); nqp::bindattr_i(self, MixBase, '$!c', 3); nqp::bindattr_i(self, MixBase, '$!d', 4); nqp::bindattr(self, MixBase, '$!obj', 'hello'); self }
  method show() { 'a=' ~ nqp::getattr_i(self, MixBase, '$!a') ~ ' b=' ~ nqp::getattr_i(self, MixBase, '$!b') ~ ' c=' ~ nqp::getattr_i(self, MixBase, '$!c') ~ ' d=' ~ nqp::getattr_i(self, MixBase, '$!d') } }
role Extra { has $!extra; }
my $o := MixBase.new.fill; say('before: ' ~ $o.show); $o.HOW.mixin($o, Extra); say('after:  ' ~ $o.show); say('obj: ' ~ nqp::getattr($o, MixBase, '$!obj'));
