use KB2Base;
my $before = KB2Base.new(small => 5, ratio => 1.5e0, thing => 'thing');
use KB2AugmentBase;
say $before.more, ' ', $before.ratio, ' ', KB2Base.new(small => 6, thing => 'other').more;
