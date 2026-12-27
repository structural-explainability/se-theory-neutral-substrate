/-
Copyright (c) 2026 Denise M. Case. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Denise M. Case
-/
module

import SE.NeutralSubstrate.Neutrality.Sufficiency

/-!
# Sufficiency Tests

Compile-time API tests for
`SE.NeutralSubstrate.Neutrality.Sufficiency`.
-/

set_option autoImplicit false

namespace SETest.NeutralSubstrate.Neutrality.Sufficiency

#check SE.NeutralSubstrate.Neutrality.extensionStability_of_restricted_of_commonGround
#check SE.NeutralSubstrate.Neutrality.neutral_of_restricted_of_commonGround

end SETest.NeutralSubstrate.Neutrality.Sufficiency
