# Repossesses KB6A's class (augment, and a MOP change at BEGIN) and KB6A's
# %registry (a store at BEGIN).
use MONKEY-TYPING;
use KB6A;
augment class Thing { method added { 'added by B' } }
BEGIN { %KB6A::registry<b> = 2 }
