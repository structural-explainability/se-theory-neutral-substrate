# Design Decisions

This file records design rationale.
Lean source defines the formal semantics;
`reference/` declares public-surface classification and traceability.
This file does not introduce additional assumptions or requirements.

## Object Language and Metalanguage

Object-language propositions use an arbitrary carrier.
Entailment judgments are Lean propositions about that carrier.

Object-language negation and contradiction remain distinct from Lean `Not`
and `False`.
This preserves the distinction among an asserted proposition,
its negation, an attribution of it, and an entailment judgment about it.

The shared language does not require finite enumeration, decidable equality,
or decidable entailment.

## Commitment Theories and Consequence

Commitment theories are sets of object-language propositions.
Combination and adjoining use ordinary set operations.

Consequence remains abstract.
Its structural laws are stated in Lean;
additional logical principles require explicit assumptions.

Consistency is defined through non-entailment of contradiction.
It is not built into every commitment theory, since inconsistent theories
must remain representable.

Generalized cut supports reasoning about arbitrary collections of entailed
commitments without assuming finite enumeration.

## Frameworks and Admissibility

Candidate frameworks remain distinct from their commitment theories.
Grounding and documentation are represented separately from commitments.

Admissibility is a predicate on candidates rather than a property made true
by the carrier's construction.
Its abstract grounding and documentation predicates
require justification in concrete realizations.

No identification with other theories' frame or
interpretation structures is implicit.

## Referential Interfaces

A referential regime composes distinct individuation, co-reference, and
persistence accounts.

- Individuation distinguishes candidate presentations, admissibility,
  singular unity, and same-unit identity.
- Co-reference concerns references to the same referent.
- Persistence concerns strict diachronic identity across settings.

The interfaces do not identify these judgments with carrier equality,
identifier equality, observational agreement, provenance, or succession.

Supplying the interfaces does not establish substantive criteria or
compatibility among the accounts.
Those require explicit constructions and justified semantic connections.

## Joint Compatibility of Referential Commitments

The existing `FrameworkCompatibleCommitmentSet` definition requires
the complete commitment set to remain consistent when combined
with each admissible framework.

Individual compatibility is insufficient.
Two propositions may each be compatible with an admissible framework
while their conjunction is inconsistent with that framework.
Their separate acceptance therefore does not justify accepting both.

The requirement is evaluated against each admissible framework.
It does not require all admissible frameworks to be mutually
consistent when their commitments are combined.

Compatibility is distinct from entailment.
The openness of the admissible framework class does not imply that
every identity proposition not entailed by the referential commitments
is rejected by some admissible framework.
No such criterion-openness assumption is adopted or established.

Under `ReferentialCommonGround`, the requirement applies to the
complete set of referential commitments.
Permitted attribution propositions are already entailed by those
commitments and do not independently add the propositions attributed
to their sources.

The unresolved design obligation is to establish, for a concrete
referential realization:

- which propositions are justified as referentially fixed,
  including whether that fixing is closed under the consequences of the
  substrate's commitments;
- whether the resulting commitment set remains compatible with
  every admissible framework;
- how framework-dependent identity judgments are distinguished
  from substrate commitments;
- whether the individuation, co-reference, and persistence accounts
  support compatible referential commitments.

The abstract interfaces do not establish these facts for a
particular realization.
The conditional neutrality theorems do not independently discharge
their required hypotheses.

No universal identity criterion, additional neutrality axiom,
or general compatibility decision procedure is introduced here.

## Attribution and Aboutness

Establishing that a source asserts a proposition does not establish the
asserted proposition.

A concrete attributional basis must justify the attribution;
identifiers, records, and provenance do not establish
that basis merely by being present.

Aboutness/classification does not itself establish
denotation, co-reference, same-unit identity, persistence,
or referential fixing.

## Proof Boundaries

Under Referential Common Ground, foundational restriction is proved
sufficient for extension stability and neutrality.

That result does not establish neutrality by design,
which additionally requires a permitted design-time guarantee basis.

The full `CharacterizationHypothesis` is an explicit condition on realizations.
Theorems assuming that condition must not be described as independently
deriving it from the minimal interfaces.

## Access to Definitions

Definitions needed across module boundaries must provide an explicit access
path through an exposed body or a controlled theorem API.

Use `@[expose]` where unfolding is intended.
Otherwise provide appropriate characterization,
introduction, or elimination lemmas.

Public imports and definition exposure serve different purposes:
public imports provide access to declarations;
exposure supports unfolding.

---

<!-- markdownlint-disable MD024 -->

## Standing Rules

Standing rules are continuing safeguards against misinterpretation
or overclaiming.
They are addressed by documentation practice rather than by additional proofs.
Unresolved scientific questions and potential weaknesses
are recorded in [DOUBTS.md](./DOUBTS.md).

### SR-001. Characterization Hypothesis

#### Research criterion

Scientific Adequacy

#### Context

A reader might interpret the neutrality characterization
as something derived from the minimal interfaces.
But `CharacterizationHypothesis` is an explicit condition on a realization.

#### Basis

The associated equivalence theorems establish relationships
under their stated conditions.
They do not independently prove that
every realization satisfies `CharacterizationHypothesis`.

#### Rules

1. Always identify the characterization hypothesis when describing results that depend on it.
2. Do not present conditional conclusions as unconditional consequences of the minimal interfaces.

This limitation is recorded in the Proof Boundaries section of
[DECISIONS.md](DECISIONS.md).

### SR-002. Neutrality Versus Neutrality by Design

#### Research criterion

Scientific Adequacy

#### Context

A reader might confuse establishing neutrality with establishing the stronger property of neutrality by design.

The latter includes a permitted design-time guarantee basis.

#### Basis

`neutral_of_restricted_of_commonGround` establishes neutrality under foundational restriction and Referential Common Ground.

It does not independently establish neutrality by design.

The separate theorem `neutralByDesign_iff_foundationalLayerRestricted` establishes a stronger conditional equivalence using `CharacterizationHypothesis`, Contestability, and Referential Common Ground.

#### Rules

1. Distinguish semantic neutrality from neutrality by design.
2. State additional assumptions whenever claiming the stronger result.

The Proof Boundaries section of [DECISIONS.md](DECISIONS.md) records this distinction.

<!-- markdownlint-enable MD024 -->
