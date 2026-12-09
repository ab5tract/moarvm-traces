# I4 of the review, a fact it did not have: a native sub that was called
# while its module was compiled is written with its body's names and
# argument arrays; the loading process reads them (NativeCall.c 110-129) and
# Rakudo's setup then builds the body again over them (nativecall.c 590,
# 640-644), because a body that was read has no library handle. Under
# LeakSanitizer the reader's blocks (NativeCall.c 114, 118, 119) are leaks.
use lib 'modlib';
use KB4Native;
say "abs: ", kb4-abs(-5), " labs: ", kb4-labs(-6);
