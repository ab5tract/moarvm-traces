# KB2, OB47: a class, and a class whose stash later units use as a registry
# (nqp::loadbytecode does not bring a unit's names to the program that
# loads it).
class KBWinBase {
    has $!first;
    has $!second;
    has int $!number;
    method fill($first, $second, $number) {
        $!first := $first; $!second := $second; $!number := $number;
        self
    }
    method show() { 'first=' ~ $!first ~ ' second=' ~ $!second ~ ' number=' ~ $!number }
}
class KBWinRegistry { }
