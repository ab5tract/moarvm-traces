# Re-review of the revised KB4 proposal, P7: what Rakudo's construction does
# with an `HAS` struct member that has a default or a named argument, today.
# Each case in its own process (RR_CASE=<number>, 0 to 9; a struct made with
# an `HAS` array aborts at a later collection today, C1), in an EVAL. Plain Raku.
#   for c in 0 1 2 3 4 5 6 7 8 9; do sh probe.sh kb5-zz rr-has-defaults.raku RR_CASE=$c; done
use NativeCall;
use MONKEY-SEE-NO-EVAL;
my @cases =
  'assign default'   => q[my class O1 is repr('CStruct') { has int64 $.h; HAS I $.inner = I.new(a => 5) }; my $o = O1.new; "inner {$o.inner.^name} {$o.inner.defined ?? 'object a=' ~ $o.inner.a !! 'TYPE OBJECT'}"],
  'call-assign .='   => q[my class O2 is repr('CStruct') { has int64 $.h; HAS I $.inner .= new(a => 5) }; my $o = O2.new; "inner {$o.inner.defined ?? 'object a=' ~ $o.inner.a !! 'TYPE OBJECT'}"],
  'named argument'   => q[my class O3 is repr('CStruct') { has int64 $.h; HAS I $.inner }; my $o = O3.new(inner => I.new(a => 5)); "inner a={$o.inner.a}"],
  'is built bind'    => q[my class O4 is repr('CStruct') { has int64 $.h; HAS I $.inner is built(:bind) }; my $o = O4.new(inner => I.new(a => 5)); "inner a={$o.inner.a}"],
  'no default'       => q[my class O5 is repr('CStruct') { has int64 $.h; HAS I $.inner }; my $o = O5.new; "inner {$o.inner.defined ?? 'object a=' ~ $o.inner.a !! 'TYPE OBJECT'}"],
  'subclass struct'  => q[my class B6 is repr('CStruct') { has int64 $.h; HAS I $.inner; submethod TWEAK { $!inner := I.new(a => 5) } }; my class D6 is B6 is repr('CStruct') { has int64 $.t }; my $o = D6.new; "nativesizeof {nativesizeof(D6)} inner a={$o.inner.a}"],
  'array default'    => q[my class O7 is repr('CStruct') { has int64 $.h; HAS int32 @.a[4] is CArray = 1, 2, 3, 4 }; my $o = O7.new; "a {(^4).map({ $o.a[$_] }).join(',')}"],
  'array named arg'  => q[my class O8 is repr('CStruct') { has int64 $.h; HAS int32 @.a[4] is CArray }; my $o = O8.new(a => CArray[int32].new(1, 2, 3, 4)); "a {(^4).map({ $o.a[$_] }).join(',')}"],
  'array in TWEAK'   => q[my class O9 is repr('CStruct') { has int64 $.h; HAS int32 @.a[4] is CArray; submethod TWEAK { @!a := CArray[int32].new(1, 2, 3, 4) } }; my $o = O9.new; "a {(^4).map({ $o.a[$_] }).join(',')} elems {$o.a.elems}"],
  'array elems'      => q[my class O10 is repr('CStruct') { has int64 $.h; HAS int32 @.a[4] is CArray }; my $o = O10.new; $o.a[1] = 7; "elems after a[1] = 7: {$o.a.elems}; gist {$o.a.gist}"],
;
for @cases[%*ENV<RR_CASE> // 0] -> (:key($name), :value($code)) {
    my $result = try EVAL "use NativeCall; my class I is repr('CStruct') \{ has int64 \$.a is rw \}; " ~ $code;
    say "$name: ", $result // "DIES: {$!.message.lines.head}";
}
