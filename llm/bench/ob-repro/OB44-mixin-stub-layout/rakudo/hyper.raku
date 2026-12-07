# OB44, the setting's own case: CORE declares int8 (natives.rakumod) and
# class Hyper with three int8 attributes after an object attribute
# (Hyper.rakumod) in one compilation unit. A role mixed into a Hyper object.
use nqp;
role Extra { has $.extra }
sub show($hyper) { 'dwim-left=' ~ $hyper.dwim-left ~ ' dwim-right=' ~ $hyper.dwim-right ~ ' assigns=' ~ $hyper.assigns ~ ' operator=' ~ $hyper.operator.name }
my $hyper = Hyper.new(&infix:<+>, :dwim-left, :dwim-right);
say 'before: ', show($hyper);
$hyper does Extra;
say 'after:  ', show($hyper);
nqp::force_gc;
say 'survived gc';
