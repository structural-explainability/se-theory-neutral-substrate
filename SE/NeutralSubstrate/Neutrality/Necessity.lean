/-
Copyright (c) 2026 Denise M. Case. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Denise M. Case
-/
module

public import SE.NeutralSubstrate.Attribution.CommonGround
public import SE.NeutralSubstrate.Neutrality.Sufficiency

/-!
# Necessity of Referential Common Ground

The converse of the sufficiency direction in
`SE.NeutralSubstrate.Neutrality.Sufficiency`:
every neutral substrate satisfies Referential Common Ground.

The referential commitments are among the substrate's commitments.
A framework that is consistent with the whole substrate is therefore
consistent with its referential part.

Under the foundational-layer restriction, the two directions combine:
a substrate is neutral exactly when Referential Common Ground holds.
The restriction is used only in the sufficiency direction.
Without it, the referential commitments can be compatible with every
admissible framework while another substrate commitment is not.

These results connect existing concepts.
They do not establish neutrality *by design*, and they do not establish
Referential Common Ground for a particular realization.
-/

set_option autoImplicit false

namespace SE.NeutralSubstrate.Neutrality

open SE.Framework
open SE.Logic
open SE.Logic.Language
open SE.Logic.Theory
open SE.NeutralSubstrate.Assumptions
open SE.NeutralSubstrate.Attribution
open SE.NeutralSubstrate.FrameworkRelative
open SE.Referent
open SE.Substrate

universe u v w x y

public section

-- RR.DEFINES: SE.NeutralSubstrate.Neutrality.commonGround_of_neutral
/--
Every neutral substrate satisfies Referential Common Ground.

The foundational-layer restriction is not assumed.
-/
theorem commonGround_of_neutral
    {L : PropositionalLanguage.{u}}
    {R : ReferentCarriers.{v}}
    {C : ConsequenceSystem L}
    {S : SubstrateSystem.{u, v, w} L R}
    {F : ReferentialFixing L R}
    {A : AttributionSystem.{u, x} L}
    {B : AttributionalBasisFixing C A}
    {s : S.Carrier}
    {M : FrameworkSystem.{u, y} L.carrier}
    (hneutral : Neutral C S s M) :
    ReferentialCommonGround C S F A B s M := by
  apply referentialCommonGround_of_frameworkCompatibleCommitmentSet
  apply frameworkCompatibleCommitmentSet_iff.mpr
  intro framework hframework
  apply consistent_of_not_entailsBottom
  intro hbot
  refine not_entailsBottom_of_consistent
    (extensionStability_iff.mp
      (extensionStability_of_neutral hneutral) framework hframework) ?_
  apply C.cut
    (U := combine (ReferentialCommitments C S F s) (M.commitments framework))
    ?_ hbot
  intro q hq
  rcases mem_combine_iff.mp hq with hqRef | hqF
  · exact entails_substrateFrameworkCommitments_of_substrateCommitment
      (substrateCommitment_of_mem_referentialCommitments hqRef)
  · rw [substrateFrameworkCommitments_eq]
    exact C.entailsOfMem (mem_combine_iff.mpr (Or.inr hqF))

-- RR.DEFINES: SE.NeutralSubstrate.Neutrality.neutral_iff_commonGround_of_restricted
/--
When the foundational layer is restricted to the permitted classes,
a substrate is neutral exactly when Referential Common Ground holds.
-/
theorem neutral_iff_commonGround_of_restricted
    {L : PropositionalLanguage.{u}}
    {R : ReferentCarriers.{v}}
    {C : ConsequenceSystem L}
    {S : SubstrateSystem.{u, v, w} L R}
    {F : ReferentialFixing L R}
    {A : AttributionSystem.{u, x} L}
    {B : AttributionalBasisFixing C A}
    {s : S.Carrier}
    {M : FrameworkSystem.{u, y} L.carrier}
    (hrestricted :
      FoundationalLayerRestrictedToPermittedClasses C S F A B s) :
    Neutral C S s M ↔
      ReferentialCommonGround C S F A B s M :=
  ⟨commonGround_of_neutral,
    neutral_of_restricted_of_commonGround hrestricted⟩

end

end SE.NeutralSubstrate.Neutrality
