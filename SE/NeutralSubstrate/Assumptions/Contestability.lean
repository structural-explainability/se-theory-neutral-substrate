/-
Copyright (c) 2026 Denise M. Case. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Denise M. Case
-/
module

public import SE.NeutralSubstrate.Classification.ContestedCausalOrNormative
public import SE.NeutralSubstrate.DesignTimeGuarantee
public import SE.NeutralSubstrate.FrameworkRelative.Invariant
public import SE.NeutralSubstrate.FrameworkRelative.InvariantRefutation

/-!
# Contestability

This module formalizes:

- `se100.assump.Contestability` — Contestability

Contestability states that no contested causal or normative proposition is
guaranteed framework-invariant at design time.

The assumption does not state that every contested proposition is actually
framework-variant. It states that framework invariance for such a proposition
cannot be established from a permitted design-time basis.

A sufficient condition is also given:
some admissible framework refutes each contested proposition.
Whether such frameworks exist is a question about a realization.

No decidability, finiteness, enumeration, or effective search procedure is
assumed.
-/

set_option autoImplicit false

namespace SE.NeutralSubstrate.Assumptions

open SE.Framework
open SE.Logic
open SE.Logic.Language
open SE.NeutralSubstrate.Classification
open SE.NeutralSubstrate.FrameworkRelative
open SE.Referent
open SE.Substrate

universe u v w x y z

public section

-- RR.DEFINES: SE.NeutralSubstrate.Assumptions.Contestability
-- RR.IMPLEMENTS: se100.assump.Contestability
/--
No contested causal or normative proposition is guaranteed
framework-invariant at design time.

This formalizes the paper's condition that no `p ∈ C_cn` is guaranteed
framework-invariant at design time.
-/
def Contestability
    {L : PropositionalLanguage.{u}}
    {R : ReferentCarriers.{v}}
    (C : ConsequenceSystem L)
    (K : CausalNormativeClassification.{u, x} L)
    (c : K.Context)
    (G : InterpretiveStatusFixing.{u, x} L K.Context)
    (S : SubstrateSystem.{u, v, w} L R)
    (F : ReferentialFixing L R)
    (s : S.Carrier)
    (M : FrameworkSystem.{u, y} L.carrier)
    (D : DesignTimeGuaranteeSystem.{z}) :
    Prop :=
  ∀ p,
    p ∈ ContestedCausalOrNormativeClass C K c G S F s →
      ¬ GuaranteedAtDesignTime D
        (FrameworkInvariantProposition C S s M p)

-- RR.DEFINES: SE.NeutralSubstrate.Assumptions.contestability_iff
/--
Contestability holds exactly when no member of the contested causal or
normative class is guaranteed framework-invariant at design time.
-/
@[simp]
theorem contestability_iff
    {L : PropositionalLanguage.{u}}
    {R : ReferentCarriers.{v}}
    {C : ConsequenceSystem L}
    {K : CausalNormativeClassification.{u, x} L}
    {c : K.Context}
    {G : InterpretiveStatusFixing.{u, x} L K.Context}
    {S : SubstrateSystem.{u, v, w} L R}
    {F : ReferentialFixing L R}
    {s : S.Carrier}
    {M : FrameworkSystem.{u, y} L.carrier}
    {D : DesignTimeGuaranteeSystem.{z}} :
    Contestability C K c G S F s M D ↔
      ∀ p,
        p ∈ ContestedCausalOrNormativeClass C K c G S F s →
          ¬ GuaranteedAtDesignTime D
            (FrameworkInvariantProposition C S s M p) :=
  Iff.rfl

-- RR.DEFINES: SE.NeutralSubstrate.Assumptions.not_guaranteedFrameworkInvariant_of_contestability
/--
A contested causal or normative proposition is not guaranteed
framework-invariant at design time.
-/
theorem not_guaranteedFrameworkInvariant_of_contestability
    {L : PropositionalLanguage.{u}}
    {R : ReferentCarriers.{v}}
    {C : ConsequenceSystem L}
    {K : CausalNormativeClassification.{u, x} L}
    {c : K.Context}
    {G : InterpretiveStatusFixing.{u, x} L K.Context}
    {S : SubstrateSystem.{u, v, w} L R}
    {F : ReferentialFixing L R}
    {s : S.Carrier}
    {M : FrameworkSystem.{u, y} L.carrier}
    {D : DesignTimeGuaranteeSystem.{z}}
    (hcontestability : Contestability C K c G S F s M D)
    {p : L.Proposition}
    (hp : p ∈ ContestedCausalOrNormativeClass C K c G S F s) :
    ¬ GuaranteedAtDesignTime D
      (FrameworkInvariantProposition C S s M p) :=
  hcontestability p hp

-- RR.DEFINES: SE.NeutralSubstrate.Assumptions.contestability_of_refuted
/--
Contestability holds when, for every contested causal or normative
proposition, some admissible framework refutes it: the substrate combined
with that framework entails its object-language negation.

A refuted proposition is not framework-invariant, and design-time guarantees
are sound, so no permitted basis guarantees its invariance.
-/
theorem contestability_of_refuted
    {L : PropositionalLanguage.{u}}
    {R : ReferentCarriers.{v}}
    {C : ConsequenceSystem L}
    {K : CausalNormativeClassification.{u, x} L}
    {c : K.Context}
    {G : InterpretiveStatusFixing.{u, x} L K.Context}
    {S : SubstrateSystem.{u, v, w} L R}
    {F : ReferentialFixing L R}
    {s : S.Carrier}
    {M : FrameworkSystem.{u, y} L.carrier}
    {D : DesignTimeGuaranteeSystem.{z}}
    (hrefuted :
      ∀ p,
        p ∈ ContestedCausalOrNormativeClass C K c G S F s →
          ∃ framework,
            framework ∈ FrameworkClass C M ∧
              C.entails
                (SubstrateFrameworkCommitments S s M framework)
                (L.neg p)) :
    Contestability C K c G S F s M D := by
  apply contestability_iff.mpr
  intro p hp hguaranteed
  obtain ⟨framework, hframework, hneg⟩ := hrefuted p hp
  exact
    not_entails_neg_of_frameworkInvariantProposition
      (holds_of_guaranteedAtDesignTime hguaranteed)
      hframework
      hneg

end

end SE.NeutralSubstrate.Assumptions
