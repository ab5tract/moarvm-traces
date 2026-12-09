# Review of Task 6 (OB121): Rakudo module loads that repossess (augment of
# a module's class and of setting types, a store into a module's hash at
# BEGIN), with fresh objects made at BEGIN right before each load, and one
# load at run time (require) after fresh objects. KB6P (a MOP change to a
# module's parameterization) is not loaded here: its precompilation is
# refused by the serializer (run.sh runs it alone).
use lib $*PROGRAM.parent.add('lib').absolute;
BEGIN { my @fresh = (^2000).map({ [$_, ~$_] }); Nil }
use KB6C;
BEGIN { my @fresh = (^2000).map({ class { } }); Nil }
use KB6A;
BEGIN { my @fresh = (^2000).map({ my $h = %(a => $_) }); Nil }
use KB6B;
use KB6D;
say 'Str augment: ', 'hi'.kb6-shout, '; Int augment: ', 21.kb6-twice;
say 'Thing methods: ', <base added d>.map({ Thing.^can($_) ?? $_ !! "no $_" }).join(' ');
say 'Thing.new.added: ', Thing.new.added, '; .d: ', Thing.new.d;
say 'registry: ', %KB6A::registry.keys.sort.join(',');
my @fresh = (^2000).map({ [$_, ~$_] });
my $outcome = 'loaded';
{
    require ::('KB6E');
    CATCH { default { $outcome = 'refused: ' ~ .message.lines.head } }
}
say "require KB6E at run time: $outcome";
