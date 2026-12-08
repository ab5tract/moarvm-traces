# KB2 part 2, OB53: a unit that is whole, loaded after another unit's load
# was refused or threw: "something else".
use KBP2A;
class KBP2GoodThing {
    has $!name;
    method named($name) { $!name := $name; self }
    method name() { $!name }
}
class KBP2Good {
    method thing() { KBP2GoodThing.new.named('good').name }
}
nqp::bindkey(KBP2Registry.WHO, 'good', KBP2Good);
