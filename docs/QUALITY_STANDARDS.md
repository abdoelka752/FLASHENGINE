# FLASHENGINE — Quality and Engineering Standards

These standards define how approved work must be designed, implemented, tested, documented, and reviewed. They do not authorize new features or override `AGENTS.md`, `docs/DECISIONS.md`, or explicit owner instructions.

## 1. Scope and change discipline

- Implement only the requested and approved behavior.
- Define acceptance criteria before implementation.
- Keep each change focused on the smallest set of files and responsibilities.
- State what must remain unchanged and test those invariants.
- Do not bundle unrelated refactors, formatting churn, speculative improvements, or new features.
- If the task reveals a need to change scope or an accepted decision, stop and request approval.

## 2. Search and reuse

Before creating a function, type, component, system, utility, dependency, or public API:

1. Search the repository, including call sites, tests, docs, and relevant history.
2. Search existing Blood standard-library and package APIs.
3. Inspect upstream source and package manifests where behavior or dependencies are involved.
4. Identify an existing implementation that can be reused or extended.
5. If no suitable implementation exists, document the search and explain why a new implementation is necessary.

Do not create parallel implementations for the same responsibility. Do not copy/paste shared logic. Avoid both duplication and premature abstraction: extract shared behavior only when it has a stable, demonstrated common responsibility.

## 3. Architecture and design

- Keep modules cohesive, with explicit responsibilities, ownership, and dependencies.
- Keep dependency direction deliberate; avoid circular dependencies and hidden coupling.
- Separate policy from platform mechanisms and keep editor/tooling concerns out of runtime code.
- Use SOLID principles where they fit the problem and Blood's actual capabilities.
- Use design patterns only when they solve a demonstrated design problem. Record the problem and trade-offs; do not force patterns into simple code.
- Prefer data-oriented, cache-conscious structures for measured hot paths; justify other designs.
- Keep APIs small, explicit, consistent, and difficult to misuse.
- Avoid god objects, oversized functions, global mutable state, hidden side effects, unnecessary layers, speculative configurability, and spaghetti code.
- Make ownership, resource lifetime, error propagation, and shutdown behavior explicit.

## 4. Blood language and documentation compliance

- Verify every Blood syntax feature, standard-library API, package API, and compiler capability against the project's selected compiler version.
- Prefer official Blood documentation and upstream source. Record exact references in relevant technical docs.
- Check ownership, borrowing, concurrency, error, platform, and stability semantics before relying on an API.
- Do not translate assumptions from Rust, C, or another language into guessed Blood syntax.
- Do not rely on undocumented, experimental, or unstable behavior without clearly documenting the risk and obtaining approval where it changes project risk.

## 5. Public component and API documentation

Every new or materially changed public component, system, type, or API must document:

1. **Purpose:** what it is and which problem it solves.
2. **Motivation:** why the engine needs it and why this design was selected.
3. **Model:** internal data, lifecycle, state transitions, and execution flow.
4. **Usage:** verified Blood examples and expected calling sequence.
5. **Responsibilities:** what it owns and what it is allowed to do.
6. **Non-responsibilities:** what it explicitly does not do.
7. **Relationships:** dependencies, consumers, ownership, and interactions with other modules.
8. **Correctness:** invariants, edge cases, invalid states, and error behavior.
9. **Performance:** complexity, hot paths, allocations/copies, synchronization, and trade-offs.
10. **Verification:** tests and acceptance criteria.

For example, Transform documentation must define the supported meaning of local and world position/rotation/scale, composition rules, hierarchy behavior if supported, update/propagation rules, consumers, and unsupported operations. Do not imply parent-child transforms or other features exist until implemented and tested.

Documentation must describe actual behavior, not intended future behavior. Update docs and examples in the same change as behavior changes.

## 6. Dependencies and supply-chain review

Before adding or updating a dependency:

- Search for an existing in-project or Blood standard-library capability.
- Explain why the dependency is necessary and why existing code cannot satisfy the requirement.
- Inspect its license, maintenance state, version compatibility, transitive dependencies, package manifest, and runtime implementation.
- Audit for FFI, native source files, generated native code, external binaries, and hidden platform helpers.
- Confirm compliance with the strict Blood-only policy.
- Record the exact version and source.
- Obtain owner approval before introducing a new runtime dependency.

A dependency must not be accepted merely because its surface API is written in Blood.

## 7. Runtime performance and memory

- Establish a correct baseline before optimizing.
- Avoid avoidable per-frame allocations, repeated computations, unnecessary copies, blocking work, and unbounded queues.
- Consider cache locality and data layout for hot loops, but verify with representative workloads.
- Make resource creation, ownership, release, and failure cleanup explicit.
- Prevent leaks, stale handles, use-after-release, unbounded growth, and uncontrolled contention.
- Do not introduce object pools, custom allocators, SIMD paths, job systems, or complex caches without a demonstrated need and evidence.
- Any performance claim must include reproducible benchmark evidence, workload, build mode, compiler version, machine details, and before/after comparison where applicable.
- Never trade correctness or determinism for an unmeasured performance assumption.

## 8. Testing and regression prevention

For each change, select appropriate tests from:

- Unit tests for isolated behavior.
- Integration tests for module interactions.
- Regression tests for fixed defects.
- Property/model tests for invariants and state spaces where useful.
- Failure-path tests for invalid input, resource failure, and shutdown.
- Stress and performance tests for relevant scale-sensitive behavior.

Requirements:

- Every fixed bug should receive a regression test where feasible.
- Test normal cases, boundaries, invalid states, and failure behavior.
- Prefer deterministic tests and controlled clocks/randomness.
- Keep tests focused and repeatable.
- A successful compile is not a substitute for tests.
- If a test cannot be run, state why and do not claim it passed.

## 9. API compatibility and change safety

- Search all call sites and dependents before changing a public API.
- Avoid breaking changes unless explicitly requested and approved.
- For an approved breaking change, document migration steps, affected modules, and compatibility impact.
- Do not delete or silently replace existing public behavior.
- Add compatibility or migration tests when interfaces or serialized data formats change.
- Keep API naming, error behavior, ownership rules, and lifecycle semantics consistent.

## 10. AI agent autonomy and approval boundaries

Agents may independently:
- Read and search repository content.
- Research official documentation and upstream source.
- Analyze code and identify risks.
- Propose alternatives and implementation plans.
- Implement the exact approved task within established constraints.
- Add tests and documentation required by that task.

Agents must request explicit owner approval before:
- Adding unrequested features or expanding scope.
- Introducing a new runtime dependency.
- Deleting or replacing an existing subsystem or public API.
- Changing architecture, module boundaries, or an accepted decision.
- Changing the Blood-only / no-FFI rule.
- Changing target platforms or product scope.
- Performing destructive repository operations, rewriting history, or force-pushing.

A suggestion is not authorization. Silence is not approval. If approval is needed, pause the affected change; continue only independent, already-approved work.

## 11. Completion and evidence

Use precise status language:

- **Proposed:** design only; not implemented.
- **Implemented:** code exists; verification may still be pending.
- **Compiled:** compiler/build check passed; tests may still be pending.
- **Tested:** named tests ran and passed; report the commands and scope.
- **Verified:** required tests and relevant integration evidence passed.
- **Complete:** all task acceptance criteria, docs, and required evidence are satisfied.

Every completion report must state:
- What changed and why.
- Existing code/APIs reused.
- Files and public APIs affected.
- Tests/checks run with exact outcomes.
- Benchmark evidence for performance claims.
- Known limitations, failures, and remaining work.

Never fabricate output, screenshots, metrics, test results, or platform support.
