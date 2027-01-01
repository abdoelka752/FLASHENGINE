# FLASHENGINE — Agent and Contributor Rules

These rules are mandatory for every AI agent, contributor, and change in this repository. They are project constraints, not optional suggestions.

## 1. Project identity and scope

FLASHENGINE is a 2D + 3D game engine research and development project. Its implementation language is Blood.

Build only what the owner has requested or explicitly approved. Do not invent features, systems, components, tools, abstractions, roadmap items, or design directions. Do not expand scope because an idea seems useful. If a requirement is ambiguous or a proposed addition changes scope, stop and ask before implementing it.

The repository, its documentation, existing code, accepted decisions, and explicit owner instructions are the source of truth. Do not replace them with personal assumptions.

## 2. Hard language boundary

The accepted implementation language is Blood (`.blood`) only.

Forbidden in engine-owned implementation:
- C, C++, Rust, C#, Objective-C, Swift, Java, JavaScript or other implementation languages.
- Native FFI, C ABI bindings, handwritten platform shims, native plugins or hidden native helpers.
- Dependencies whose required runtime implementation violates the above boundary.

Documentation may discuss other languages and external projects for research. Build tools may be used to compile Blood, but they must not become part of the engine runtime.

Do not infer that a library is Blood-only because its public API is written in Blood. Inspect its package manifest and transitive platform implementation. In particular, upstream `pkg/ui` currently declares `ffi` and native C / Objective-C host sources; it is not accepted under this strict policy.

Only the project owner may relax this rule.

## 3. Mandatory understand → search → plan → implement workflow

Before changing code, an agent MUST complete these steps in order:

1. **Understand the task:** restate the exact requested behavior, scope, constraints, and acceptance criteria. Separate explicit requirements from assumptions.
2. **Read project instructions:** read `AGENTS.md`, `README.md`, the relevant architecture/roadmap/research documents, and any module-specific instructions.
3. **Inspect the existing implementation:** map the relevant folders, modules, public APIs, call sites, dependencies, tests, and current behavior. Read the actual implementation, not just filenames or summaries.
4. **Search before creating:** search the entire repository for existing functions, types, components, systems, utilities, interfaces, and equivalent behavior. Inspect relevant history and decisions when needed. Check Blood's official documentation and upstream source for existing language/library capabilities.
5. **Reuse first:** if a suitable implementation already exists, use or extend it. Do not create a second implementation of the same responsibility. If the existing implementation is unsuitable, explain the concrete limitation and propose the smallest justified change before replacing or duplicating it.
6. **Plan the smallest change:** identify the exact files and APIs to change, dependencies, data flow, risks, compatibility concerns, and tests. Do not introduce unrelated cleanup or speculative improvements.
7. **Implement only the approved scope:** no bonus features, speculative systems, unrequested refactors, or silent changes to established behavior.
8. **Verify and report:** run relevant formatting, compiler checks, tests, integration checks, and benchmarks where applicable. Report exact commands and real outcomes, including failures and limitations.

If a step cannot be completed because information or tooling is missing, state the blocker. Never pretend that inspection, research, or testing happened when it did not.

## 4. No duplication and no reinvention

- Never add a function, component, system, type, utility, or subsystem before searching for an existing equivalent.
- Prefer extending and composing existing code over creating parallel implementations.
- Before adding a new public API, document why existing APIs cannot satisfy the requirement.
- Do not copy/paste logic across modules. Extract shared behavior only when there is a real repeated responsibility and the abstraction is justified.
- Do not rename, replace, remove, or redesign existing functionality without an explicit requirement or owner approval.
- Preserve established behavior and compatibility unless the task explicitly asks to change them.
- If the repository already contains the requested functionality, do not rebuild it. Report where it lives and how it can be reused.
- If a previous decision rejected an approach or feature, treat it as prohibited unless the owner explicitly reopens that decision.

## 5. Blood documentation and API verification

Blood is its own language. Never assume that syntax, types, standard-library functions, memory behavior, concurrency behavior, or compiler features work like Rust, C, or another language.

Before using any Blood feature or API:

1. Find the relevant official Blood documentation and, when necessary, the upstream implementation/source.
2. Verify that the feature exists in the project's selected compiler version.
3. Check its exact syntax, semantics, limitations, ownership/lifetime rules, error behavior, and platform support.
4. Prefer stable, documented APIs. Clearly mark experimental or unsupported capabilities.
5. Record the source/reference used in the relevant technical documentation.

Do not invent APIs, guess function signatures, or write code based on unverified examples.

## 6. Documentation is part of implementation

Every new or materially changed public concept, component, system, or API must have clear documentation before or alongside its implementation.

For each component/API, explain:

- **What it is:** its role and responsibility in the engine.
- **Why it exists:** the problem it solves and why this design was selected.
- **How it works:** its internal model, lifecycle, data flow, and interactions with other systems.
- **How to use it:** verified Blood examples and the expected usage sequence.
- **What it can do:** supported operations and boundaries.
- **What it must not do:** non-responsibilities and forbidden usage.
- **Dependencies and ownership:** what it depends on, what owns its data/resources, and who calls it.
- **Performance considerations:** expected cost, hot paths, allocations, and known trade-offs.
- **Failure cases and limitations:** invalid states, errors, platform gaps, and edge cases.
- **Verification:** tests and acceptance criteria proving the documented behavior.

Example: when documenting a Transform component, explain what a Transform represents, why entities need it, how position/rotation/scale are stored and combined, how parent-child transforms (if supported) affect world transforms, how other systems read or update it, and which operations are intentionally outside its responsibility. Do not claim unsupported behavior.

Keep documentation synchronized with code. If behavior changes, update its documentation and examples in the same change. Do not create documentation that describes imagined or unimplemented functionality.

## 7. Architecture and coding standards

Use established engineering principles and appropriate design patterns to keep the engine modular, maintainable, reusable, and efficient.

- Apply SOLID where it fits the language and subsystem; do not force object-oriented structures onto data-oriented hot paths.
- Select design patterns because they solve a demonstrated problem, not to decorate the architecture.
- Keep each module focused with clear responsibilities and explicit ownership.
- Separate engine core, platform boundary, renderer, physics, assets, editor, and tooling responsibilities.
- Prefer data-oriented storage and cache-friendly access for performance-critical runtime paths; document justified exceptions.
- Reuse shared behavior through clear APIs; avoid duplicated logic and unnecessary coupling.
- Avoid global mutable state, hidden side effects, oversized functions, circular dependencies, and spaghetti architecture.
- Avoid premature abstractions, unnecessary layers, speculative flexibility, and empty placeholder modules.
- Keep functions focused and avoid avoidable allocations, repeated work, blocking operations, and expensive per-frame operations.
- Make error handling and resource lifetimes explicit. Do not silently swallow errors or leak resources.
- Choose patterns and optimizations based on measured needs and actual Blood capabilities.

## 8. Tests, performance, and evidence

A feature is not complete because code was written. Completion requires:
- successful compiler/build/check appropriate to the change;
- relevant automated tests, including regression tests for fixed defects;
- integration or manual evidence when appropriate;
- documentation updated and consistent with behavior;
- benchmark evidence for any performance claim.

Tests must cover normal behavior, edge cases, invalid inputs/states, and failure paths. Prefer deterministic tests independent from wall-clock time where possible.

For performance claims, use reproducible release-build benchmarks, warm up first, repeat runs, report distributions, and include machine/toolchain details. Compare against a baseline when making improvement claims.

Never fabricate test output, screenshots, FPS, memory figures, benchmark results, or successful platform support. Clearly distinguish verified facts, hypotheses, and unresolved questions.

## 9. Git workflow and project continuity

- Use the `main` branch unless the owner explicitly requests another branch.
- Make focused commits with descriptive messages.
- Never force-push or rewrite history without explicit approval.
- Inspect the current tree, relevant files, and latest commit before editing.
- Search existing issues, commits, docs, and code before proposing work already completed or rejected.
- Update the relevant docs when architecture, scope, decisions, or status change.
- Do not mark roadmap work complete without its acceptance evidence.
- At the end of a task, report what changed, what was reused, what was tested, what failed, and what remains blocked.

## 10. Phase 0 stop condition

Do not begin the engine runtime until a pure-Blood proof demonstrates:
1. native process execution;
2. interactive window creation;
3. keyboard and pointer input;
4. GPU device and presentation access;
5. shader or equivalent GPU program execution;
6. clean shutdown and resource release.

Audio output also needs a documented, technically credible Blood-only path before it is treated as a supported engine capability.

If any required capability cannot be met without forbidden native code, record the blocker and stop. Do not bypass the rule or quietly substitute a native implementation.
