# KB2 part 2, OB53: a later unit that changes the STable of KBP2A's integer
# type (its type check cache), so that it repossesses it, and has a class
# of its own that nothing reads while the unit is loaded.
use KBP2A;
BEGIN { nqp::settypecache(kbp2_int, [kbp2_int]); }
class KBP2LoadThing {
    has $!name;
    method named($name) { $!name := $name; self }
    method name() { $!name }
}
nqp::bindkey(KBP2Registry.WHO, 'load-handle', nqp::scgethandle(nqp::getobjsc(KBP2LoadThing)));
