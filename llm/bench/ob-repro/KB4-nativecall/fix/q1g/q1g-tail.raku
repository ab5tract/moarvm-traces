# Run twice in one directory: the first run precompiles KBNTail, the second
# loads it. Prints the view's length and what index 3 does.
use lib '.';
use NativeCall;
use KBNTail;
my $holder = KBNTailHolder.new(head => 1, t => 77);
say 'elems of the view of @.a[3] (room 4): ', (try $holder.a.elems) // "dies: $!";
my $stored = try { $holder.a[3] = 9; 'stored' } // "refused: $!";
say 'index 3: ', $stored;
say 't after: ', $holder.t;
my $last = KBNTailUnusedLast.new;
say 'elems of the view of @.b[5] (last row candidate): ', (try $last.b.elems) // "dies: $!";
