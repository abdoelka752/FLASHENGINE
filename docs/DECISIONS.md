# FLASHENGINE — Decision Log

This file is the durable record of project decisions. Agents must read it before proposing or changing architecture, dependencies, scope, or implementation policy.

Only decisions explicitly made by the owner or confirmed in the repository are recorded as accepted. Proposals and unresolved questions must never be presented as approved decisions.

## Decision status

- **Accepted:** approved project constraint; do not change without owner approval.
- **Rejected:** explicitly disallowed; do not revive without owner approval.
- **Provisional:** working direction that still requires validation.
- **Open:** unresolved question; do not assume an answer.

## Current project decisions

### DEC-001 — FLASHENGINE targets both 2D and 3D

- **Status:** Accepted
- **Decision:** The intended engine scope includes both 2D and 3D.
- **Reason:** Explicit project goal.
- **Consequence:** Neither dimension should be silently dropped or treated as an unapproved scope expansion.
- **Revisit:** Only if the owner explicitly changes project scope.

### DEC-002 — Blood is the only engine implementation language

- **Status:** Accepted
- **Decision:** Engine-owned implementation must be written entirely in Blood.
- **Forbidden:** C, C++, Rust, C#, Objective-C, Swift, Java, JavaScript, native FFI, handwritten native shims, hidden native helpers, and dependencies whose runtime implementation violates this boundary.
- **Reason:** Explicit owner requirement.
- **Consequence:** A feature that cannot be implemented within this boundary is a blocker; agents must stop and report it rather than bypassing the rule.
- **Revisit:** Only with explicit owner approval.

### DEC-003 — No native FFI or hidden native platform implementation

- **Status:** Accepted
- **Decision:** No engine-owned runtime feature may rely on native FFI or concealed non-Blood platform code.
- **Reason:** Required by the strict Blood-only interpretation.
- **Consequence:** A Blood-facing API is not sufficient proof. Inspect package manifests and transitive implementation sources.
- **Revisit:** Only with explicit owner approval.

### DEC-004 — Upstream Blood `pkg/ui` is not an accepted dependency under the current policy

- **Status:** Rejected
- **Decision:** Do not use upstream `pkg/ui` as the engine's platform/windowing implementation while it declares FFI and native C / Objective-C host sources.
- **Reason:** Its implementation crosses the current no-FFI / no-hidden-native-code boundary.
- **Allowed use:** Study its public API and design concepts as research only; do not depend on it in engine-owned runtime code.
- **Revisit:** Only if upstream implementation changes and is re-audited, or the owner explicitly relaxes the policy.

### DEC-005 — Phase 0 feasibility gate must pass before engine runtime implementation

- **Status:** Accepted
- **Decision:** Do not scaffold or implement the engine runtime until pure-Blood proofs demonstrate native process execution, interactive window creation, keyboard/pointer input, GPU device and presentation access, shader/program execution, clean shutdown/resource release, and a credible audio output path.
- **Reason:** The strict language boundary may block native interactive platform capabilities.
- **Consequence:** Continue research and minimal feasibility experiments only. If a critical capability requires forbidden native code, stop and report the blocker.
- **Revisit:** Only after evidence or an explicit owner-approved scope change.

### DEC-006 — Architecture is provisional until feasibility is demonstrated

- **Status:** Provisional
- **Decision:** The architecture proposal is a research model, not an implementation mandate or approved frozen design.
- **Reason:** Blood capabilities, platform access, ownership APIs, and performance have not yet been validated locally.
- **Consequence:** Do not create modules or APIs merely because they appear in the architecture proposal. Validate each design against requirements, Blood documentation, and measured constraints first.
- **Revisit:** At the Phase 0 exit review.

## Open decisions

- Target operating systems and supported hardware tiers beyond the current Windows feasibility focus.
- Final renderer/backend architecture.
- ECS storage model.
- Public API stability and semantic-versioning policy.
- Editor/runtime packaging and distribution model.

Agents must not silently decide these open items. Research and present alternatives with trade-offs, then request owner approval when a decision is required.

## Decision record template

For every material future decision, add a new entry with:

- **ID and title**
- **Status:** Accepted / Rejected / Provisional / Open
- **Date**
- **Context:** the concrete problem and constraints
- **Options considered:** at least two when the choice is material
- **Decision:** exact selected direction, or state that it remains open
- **Reasoning:** why this option was selected
- **Consequences:** benefits, costs, compatibility and risks
- **Evidence:** documentation, source links, tests, measurements or repository references
- **Revisit conditions:** what new evidence or owner instruction could change it

Never rewrite history to make an old decision appear different. Supersede it with a new entry that links to the earlier decision and explains what changed.
