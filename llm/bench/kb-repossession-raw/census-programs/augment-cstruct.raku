use KB2Struct;
my $before = KB2Struct.new(a => 2, b => 1.5e0);
use KB2AugmentStruct;
say $before.sum, ' ', KB2Struct.new(a => 3, b => 0.5e0).sum;
