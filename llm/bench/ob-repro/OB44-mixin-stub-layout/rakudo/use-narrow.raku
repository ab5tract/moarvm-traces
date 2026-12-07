# OB44, the Rakudo form: the class of lib/OB44Narrow.rakumod read from its
# precompiled file, a role mixed into an object of it.
use lib $*PROGRAM.parent.add('lib').absolute;
use OB44Narrow;
use nqp;
role Extra { has $.extra }
my $o = Holder.new.fill;
say 'before: ', $o.show;
$o does Extra;
say 'after:  ', $o.show;
say 'obj: ', $o.obj;
nqp::force_gc;
say 'survived gc';
