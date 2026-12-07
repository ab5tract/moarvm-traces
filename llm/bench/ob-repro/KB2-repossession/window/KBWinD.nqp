# KB2, OB47: a unit that keeps an object of KBWinA's class, made when the
# unit is compiled, in the stash of a lexical class. Nothing asks for that
# class when the unit is loaded, so the object stays unread until something
# refers to the class.
use KBWinA;
my class KBWinHolder { }
BEGIN { nqp::bindkey(KBWinHolder.WHO, '$kept', KBWinBase.new.fill('kept one', 'kept two', 42)); }
class KBWinD {
    method holder() { KBWinHolder }
    method kept() { nqp::atkey(KBWinHolder.WHO, '$kept') }
}
nqp::bindkey(KBWinRegistry.WHO, 'KBWinD', KBWinD);
