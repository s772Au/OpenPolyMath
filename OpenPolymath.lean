import theorems.seed_inequalities.amgm_two
import theorems.seed_inequalities.cauchy_schwarz

/-!
# OpenPolymath

Public library entry point. It imports the verified, closed theorem modules only;
open sorry skeletons stay in the `theorems` library so `lake build` still
compiles them for task tracking but the public surface never exposes a theorem
that depends on `sorry`.

Every paired formalization lives under `theorems/` as a `.lean`/`.md` pair.
Verification, pairing and attribution are delegated to RosettaLean; see
`docs/ROSETTALEAN-PROTOCOL.md`.
-/
