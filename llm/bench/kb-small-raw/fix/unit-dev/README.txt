The unit-test runs made while each item was written (zig build unit-test,
MoarVM working tree; kb-small.md section 1 says which source each saw).
  ob25-before-*        the OB25 test, alloc.h not yet changed: -Dmimalloc=false
                       (fails, c_compiler side; -swapped: the translate-c side
                       first, fails too) and the default build (passes).
                       The first file is of the test's first version: its
                       wrapping-calloc test also failed there, on the
                       translate-c side, because the discarded result let
                       the optimizer drop the call of calloc (the test keeps
                       every result since, `kept`)
  ob25-after-nomimalloc   with W2', -Dmimalloc=false: passes
  ob35-before-safe     the OB35 test, moar.h not yet changed, -Doptimize=safe
                       -Dstrip=false: the sanitizer traps in the first probe
  ob35-after-safe      with _Alignof: passes
  ob122-before-default the OB122 test with NFA.c's change taken out: fails
  ob122-after-default  with it: passes
