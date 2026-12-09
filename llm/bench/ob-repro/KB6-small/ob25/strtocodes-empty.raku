# OB25 from Raku without nqp:: ops: the methods of Str that reach
# MVM_unicode_string_to_codepoints, called on an empty string. With a method
# name as the argument only that one runs; without, all of them. On these
# builds each prints an empty list; under force-null.gdb a method that asks
# MVM_malloc for 0 bytes panics.
my @method_names = @*ARGS || <NFC NFD NFKC NFKD ords>;
for @method_names -> $method_name {
    say ".$method_name of \"\": " ~ ""."$method_name"().list.raku;
}
