# KB2, row 6 of the P6opaque table: a class, and an object of it made when
# the unit is compiled, kept in a registry class's stash.
class KBBodyBase {
    has $!a;
    has $!b;
    method fill($a, $b) { $!a := $a; $!b := $b; self }
    method show() { 'a=' ~ $!a ~ ' b=' ~ $!b }
}
class KBBodyRegistry { }
BEGIN { nqp::bindkey(KBBodyRegistry.WHO, '$kept', KBBodyBase.new.fill('a of A', 'b of A')); }
