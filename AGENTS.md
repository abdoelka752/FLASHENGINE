# FLASHENGINE — Agent and Contributor Rules

These rules are mandatory for every AI agent, contributor, and change in this repository. They are project constraints, not optional suggestions.

## 1. Project identity and scope

FLASHENGINE is a 2D + 3D game engine research and development project. Its implementation language is Blood.

Build only what the owner has requested or explicitly approved. Do not invent features, systems, components, tools, abstractions, roadmap items, or design directions. Do not expand scope because an idea seems useful. If a requirement is ambiguous or a proposed addition changes scope, stop and ask before implementing it.

The repository, its documentation, accepted decisions, and explicit owner instructions are the source of truth. Read `docs/DECISIONS.md` and `docs/QUALITY_STANDARDS.md` before work. Do not replace project decisions with personal assumptions.

## 2. Hard language boundary

The accepted implementation language is Blood (`.blood`) only.

Forbidden in engine-owned implementation:
- C, C++, Rust, C#, Objective-C, Swift, Java, JavaScript or other implementation languages.
- Native FFI, C ABI bindings, handwritten platform shims, native plugins or hidden native helpers.
- Dependencies whose required runtime implementation violates the above boundary.

Documentation may discuss other languages and external projects for research. Build tools may be used to compile Blood, but they must not become part of the engine runtime.

Do not infer that a library is Blood-only because its public API is written in Blood. Inspect its package manifest and transitive platform implementation. In particular, upstream `pkg/ui` currently declares `ffi` and native C / Objective-C host sources; it is not accepted under this strict policy.

Only the project owner may relax this rule.

## 3. Mandatory understand → inspect → search → plan → implement workflow

Before changing code, an agent MUST complete these steps in order:

1. **Understand the task:** identify the exact requested behavior, scope, constraints, and acceptance criteria. Separate explicit requirements from assumptions.
2. **Read project instructions and decisions:** read this file, `README.md`, `docs/DECISIONS.md`, `docs/QUALITY_STANDARDS.md`, and relevant architecture/research/roadmap and module-specific documents.
3. **Inspect the existing implementation:** map relevant folders, modules, public APIs, call sites, dependencies, tests, and current behavior. Read actual implementation, not just filenames or summaries.
4. **Search before creating:** search the repository, relevant history, and official Blood documentation/source for existing functions, types, components, systems, utilities, interfaces, and equivalent behavior.
5. **Reuse first:** if a suitable implementation exists, use or extend it. Do not create a second implementation of the same responsibility. If unsuitable, explain the concrete limitation and propose the smallest justified change.
6. **Plan the smallest change:** identify exact files/APIs, dependencies, data flow, invariants, risks, compatibility concerns, and tests. Do not introduce unrelated cleanup or speculative improvements.
7. **Implement only approved scope:** no bonus features, speculative systems, unrequested refactors, or silent changes to established behavior.
8. **Verify and report:** run relevant formatting, compiler checks, tests, integration checks, and benchmarks where applicable. Report exact commands and real outcomes, including failures and limitations.

If a step cannot be completed because information or tooling is missing, state the blocker. Never pretend inspection, research, or testing happened when it did not.

## 4. No duplication and no reinvention

- Never add a function, component, system, type, utility, or subsystem before searching for an existing equivalent.
- Prefer extending and composing existing code over creating parallel implementations.
- Before adding a new public API, document why existing APIs cannot satisfy the requirement.
- Do not copy/paste logic across modules. Extract shared behavior only when there is a real repeated responsibility and the abstraction is justified.
- Do not rename, replace, remove, or redesign existing functionality without an explicit requirement or owner approval.
- Preserve established behavior and compatibility unless the task explicitly asks to change them.
- If requested functionality already exists, report where it lives and how it can be reused; do not rebuild it.
- If a previous decision rejected an approach or feature, treat it as prohibited unless the owner explicitly reopens that decision.

## 5. Blood documentation and API verification

Blood is its own language. Never assume syntax, types, standard-library functions, memory behavior, concurrency behavior, or compiler features work like Rust, C, or another language.

Before using any Blood feature or API:
1. Find relevant official Blood documentation and, when necessary, upstream implementation/source.
2. Verify the feature exists in the project's selected compiler version.
3. Check exact syntax, semantics, limitations, ownership/lifetime rules, error behavior, and platform support.
4. Prefer stable, documented APIs. Clearly mark experimental or unsupported capabilities.
5. Record exact references in relevant technical documentation.

Do not invent APIs, guess function signatures, or write code based on unverified examples.

## 6. Documentation is part of implementation

Every new or materially changed public concept, component, system, or API must have clear documentation before or alongside implementation.

For each component/API, explain:
- **What it is:** role and responsibility.
- **Why it exists:** problem solved and reason for the design.
- **How it works:** internal model, lifecycle, data flow, and interactions.
- **How to use it:** verified Blood examples and expected usage sequence.
- **Capabilities and boundaries:** supported operations and what it must not do.
- **Dependencies and ownership:** dependencies, data/resource ownership, and callers.
- **Performance:** complexity, hot paths, allocations, and trade-offs.
- **Failure cases:** invalid states, errors, platform gaps, and edge cases.
- **Verification:** tests and acceptance criteria.

Example: Transform documentation must explain what a Transform represents, why it exists, how position/rotation/scale are represented and combined, hierarchy behavior if supported, how other systems consume it, and which operations are outside its responsibility. Do not claim unsupported behavior.

Keep documentation synchronized with code. Update docs and examples in the same change as behavior changes. Never document imagined or unimplemented functionality.

## 7. Architecture and coding standards

Follow `docs/QUALITY_STANDARDS.md` for detailed standards.

- Apply SOLID where it fits the language and subsystem; do not force object-oriented structures onto data-oriented hot paths.
- Select design patterns because they solve a demonstrated problem, not to decorate architecture.
- Keep modules cohesive, responsibilities explicit, and dependency direction deliberate.
- Separate engine core, platform boundary, renderer, physics, assets, editor, and tooling responsibilities.
- Prefer data-oriented storage and cache-friendly access for measured performance-critical paths; justify exceptions.
- Avoid global mutable state, hidden side effects, oversized functions, circular dependencies, god objects, and spaghetti architecture.
- Avoid premature abstractions, unnecessary layers, speculative flexibility, and empty placeholder modules.
- Avoid unnecessary allocations, repeated work, blocking operations, and expensive per-frame operations.
- Make error handling, ownership, and resource lifetimes explicit.
- Choose patterns and optimizations based on measured needs and actual Blood capabilities.

## 8. Dependency policy

Before adding or updating any dependency:
1. Search for an existing project or Blood standard-library capability.
2. Explain why existing code cannot satisfy the requirement.
3. Inspect license, maintenance, version compatibility, package manifest, transitive dependencies, and runtime implementation.
4. Audit FFI, native source files, generated native code, external binaries, and hidden platform helpers.
5. Confirm compliance with the strict Blood-only policy.
6. Record exact version and source.
7. Obtain explicit owner approval before introducing a new runtime dependency.

A Blood-facing API does not prove that its implementation is Blood-only.

## 9. Testing, performance, and evidence

A feature is not complete because code was written. Completion requires:
- successful compiler/build/check appropriate to the change;
- relevant automated tests, including regression tests for fixed defects;
- integration or manual evidence when appropriate;
- documentation updated and consistent with behavior;
- benchmark evidence for performance claims.

Tests must cover normal behavior, edge cases, invalid inputs/states, and failure paths. Prefer deterministic tests independent from wall-clock time where possible. Add a regression test for every fixed defect where feasible.

For performance claims, use reproducible release-build benchmarks, warm up first, repeat runs, report distributions, and include machine/toolchain details. Compare against a baseline when making improvement claims.

Never fabricate test output, screenshots, FPS, memory figures, benchmark results, or successful platform support. Clearly distinguish proposed, implemented, compiled, tested, and verified states.

## 10. Decisions, changes, and approval boundaries

- `docs/DECISIONS.md` is the authoritative decision log. Read it before proposing changes to scope, architecture, dependencies, or implementation policy.
- Accepted and rejected decisions cannot be silently changed. Supersede them with a new decision only after explicit owner approval.
- Before each task, define what may change and what must remain unchanged.
- Do not bundle unrelated refactors or alter behavior outside the approved scope.
- Search all call sites and dependents before changing a public API.
- Do not delete or replace an existing subsystem or public API without explicit approval.
- Agents may read, search, research, analyze, propose plans, and implement the exact approved task.
- Explicit owner approval is required before adding unrequested features, adding runtime dependencies, deleting/replacing systems or public APIs, changing architecture/module boundaries, changing target platforms/product scope, or changing the Blood-only/no-FFI rule.
- Destructive repository operations, history rewrites, and force-pushes are forbidden without explicit approval.
- A suggestion is not authorization. Silence is not approval. Pause the affected change when approval is required.

## 11. Git workflow and project continuity

- Use the `main` branch unless the owner explicitly requests another branch.
- Make focused commits with descriptive messages.
- Never force-push or rewrite history without explicit approval.
- Inspect the current tree, relevant files, and latest commit before editing.
- Search existing issues, commits, docs, and code before proposing work already completed or rejected.
- Update relevant docs when architecture, scope, decisions, or status change.
- Do not mark roadmap work complete without its acceptance evidence.
- At task end, report what changed, what was reused, what was tested, what failed, and what remains blocked.

## 12. Phase 0 stop condition

Do not begin the engine runtime until a pure-Blood proof demonstrates:
1. native process execution;
2. interactive window creation;
3. keyboard and pointer input;
4. GPU device and presentation access;
5. shader or equivalent GPU program execution;
6. clean shutdown and resource release.

Audio output also needs a documented, technically credible Blood-only path before it is treated as a supported engine capability.

If any required capability cannot be met without forbidden native code, record the blocker and stop. Do not bypass the rule or quietly substitute a native implementation.
