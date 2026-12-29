/-
Copyright (c) 2026 Denise M. Case. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Denise M. Case
-/

import Batteries.Linter
import SE.NeutralSubstrate

/-!
# Structural Explainability Lint Driver

Runs the Batteries environment linters
over declarations in this module hierarchy.

OBS: This file has no `module` header, on purpose. A file without the header
sees the bodies of all imported definitions and proofs. With the header, even
`import all` of the root module hides the bodies in its submodules, and the
linters skip those declarations without a message.

OBS: `unusedHavesSuffices` finds nothing at present. Batteries v4.37.0 has
turned its test off because of false positives. It stays in the list so that
it works again when Batteries restores it.
-/

namespace SELint

open Batteries.Linter

/--
Run the documentation linter while ignoring compiler-generated
`ofNat_ctorIdx` declarations, which have no source declaration to document.
-/
@[env_linter disabled]
def docBlameSource : Batteries.Linter where
  test declName :=
    match declName with
    | .str _ "ofNat_ctorIdx" => pure none
    | _ => docBlame.test declName
  noErrorsFound := docBlame.noErrorsFound
  errorsFound := docBlame.errorsFound
  isFast := docBlame.isFast

end SELint

#lint- only
  unusedArguments
  docBlameSource
  checkType
  synTaut
  unusedHavesSuffices
  impossibleInstance
  nonClassInstance
  simpNF
  simpComm
  in SE

def main : IO Unit :=
  pure ()
