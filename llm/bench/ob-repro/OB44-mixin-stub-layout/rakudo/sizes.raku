# OB44, the Rakudo form: the sizes a heap snapshot records for objects of
# Hyper, of Holder (lib/OB44Narrow.rakumod, read from its precompiled file)
# and of the mixin types made from them. sizes.raku SNAPSHOT_FILE; read by
# ../heap-snapshot-sizes.py.
use lib $*PROGRAM.parent.add('lib').absolute;
use OB44Narrow;
use nqp;
role Extra { has $.extra }
my $hyper-mixin  := Hyper.^mixin(Extra);
my $holder-mixin := Holder.^mixin(Extra);
my @kept;
for ^3 {
    @kept.push: Hyper.new(&infix:<+>, :dwim-left, :dwim-right);
    @kept.push: Holder.new.fill;
    @kept.push: nqp::create($hyper-mixin);
    @kept.push: nqp::create($holder-mixin);
}
nqp::mvmstartprofile(nqp::hash('kind', 'heap', 'path', nqp::decont(@*ARGS[0])));
nqp::force_gc;
nqp::mvmendprofile;
say 'wrote a heap snapshot; the mixin types are ', $hyper-mixin.^name, ' and ', $holder-mixin.^name;
