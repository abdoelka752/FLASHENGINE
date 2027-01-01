# FLASHENGINE — Agent and Contributor Rules

These rules apply to every change in this repository.

## 1. Project identity

FLASHENGINE is a 2D + 3D game engine research and development project. Its implementation language is Blood.

## 2. Hard language boundary

The accepted implementation language is Blood (`.blood`) only.

Forbidden in engine-owned implementation:
- C, C++, Rust, C#, Objective-C, Swift, Java, JavaScript or other implementation languages.
- Native FFI, C ABI bindings, handwritten platform shims, native plugins or hidden native helpers.
- Dependencies whose required runtime implementation violates the above boundary.

Documentation may discuss other languages and external projects for research. Build tools may be used to compile Blood, but they must not become part of the engine runtime.

Do not infer that a library is Blood-only because its public API is written in Blood. Inspect its package manifest and transitive platform implementation. In particular, upstream `pkg/ui` currently declares `ffi` and native C / Objective-C host sources; it is not accepted under this strict policy.

Only the project owner may relax this rule.

## 3. Research before implementation

Before implementing a subsystem:
1. Inspect current upstream Blood documentation and source.
2. Verify the relevant language and standard-library APIs against the pinned compiler.
3. Compare at least two viable designs where the choice is material.
4. Document constraints, risks, alternatives and the chosen decision.
5. Define tests and measurable acceptance criteria.

Never invent Blood syntax or assume an API exists because a similar language has it.

## 4. Engineering standards

- Prefer small, cohesive modules with explicit ownership.
- Keep platform, runtime, editor and tooling responsibilities separated.
- Prefer data-oriented storage for hot runtime paths; justify exceptions.
- Avoid premature abstraction and empty placeholder modules.
- Make failure modes explicit; do not swallow errors.
- Keep deterministic tests independent from wall-clock time where possible.
- Add regression coverage for every fixed defect.
- Benchmark release builds, warm up first, repeat runs and report distributions.

## 5. Evidence and claims

A feature is not complete because code was written. Completion requires:
- successful build/check;
- relevant automated tests;
- integration or manual evidence when appropriate;
- documented limitations;
- benchmark evidence for performance claims.

Never fabricate test output, screenshots, FPS, memory figures or successful platform support.

## 6. Git workflow

- Use the `main` branch unless the owner explicitly requests another branch.
- Make focused commits with descriptive messages.
- Never force-push or rewrite history without explicit approval.
- Inspect the current tree and latest commit before editing existing files.
- Update the relevant docs when architecture, scope or status changes.

## 7. Phase 0 stop condition

Do not begin the engine runtime until a pure-Blood proof demonstrates:
1. native process execution;
2. interactive window creation;
3. keyboard and pointer input;
4. GPU device and presentation access;
5. shader or equivalent GPU program execution;
6. clean shutdown and resource release.

If any requirement cannot be met without forbidden native code, record a blocker and stop. Do not bypass the rule.
