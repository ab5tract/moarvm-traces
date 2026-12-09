# Review of Task 6 (OB121): a module whose class, hash and parameterization
# later modules repossess at compile time.
unit module KB6A;
class Thing is export { has $.v = 1; method base { 'base' } }
our %registry = a => 1;
our constant PT = Hash[Complex,Version];
