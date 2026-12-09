# Repossesses KB6A's parameterization Hash[Complex,Version]: a MOP change
# at BEGIN. If the running program made the same parameterization before
# it loaded KB6A, KB6A's slot holds the program's (young) type object.
use KB6A;
BEGIN {
    my $type := Hash[Complex,Version];
    $type.^add_method('kb6p', my method kb6p { 'added by P' });
    $type.^compose;
}
