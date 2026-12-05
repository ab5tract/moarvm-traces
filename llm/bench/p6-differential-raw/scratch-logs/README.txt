Logs of Task 2's fix round (2026-12-05 03:16 to 04:32) that were on disk under
.superpowers/p6/ and had no copy in this repository when Task 5 removed the
scratch directories they sat beside (p6-evidence.md, "Removed from disk").
The committed records of the same runs are ../diff-p6.log, ../mutation/,
../planted-checks.txt and ../unit-final.log; these are the logs as the runs
left them, kept so that nothing is lost with the directories.

  mut-<name>.log, mut-small-<name>.log   mutant-run.sh's output per mutant
                                         (the default and the small nursery)
  by-hand-all.log, small-nursery.log     the by-hand runs and the small-nursery
                                         runs of ../mutation/
  fix-diff-p6-2.log, step0-diff-p6.log   diff.sh --programs=p6, the control against itself, in the fix
                                         round and at Task 3's Step 0
  planted-2.txt, planted/, planted-2/    planted-checks.sh's output and the
                                         per-case logs of its two runs

The per-run outputs of the programs (the directories of the same names, 4 to
66 MB each) were removed; the scripts in ../mutation/ and ../planted-checks.sh
make them again.
