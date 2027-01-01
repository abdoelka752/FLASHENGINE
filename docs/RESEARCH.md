# Blood Feasibility Research

**Status:** Initial desk research; hands-on compiler validation is pending.  
**Research baseline:** 2027-01-01.  
**Latest upstream release observed:** Blood v0.0.30, published 2027-01-01.  
**Official source:** https://github.com/anomalyco/blood

## 1. Executive summary

Blood is a general-purpose language that compiles to native code and WebAssembly. Its stated capabilities include compile-time ownership checking, no garbage collector, structured concurrency, property-based testing, model checking, compile-time code generation and a growing standard/package library.

These properties make Blood interesting for engine-core experiments. They do not, by themselves, prove that a complete interactive game engine can be implemented without native platform code.

The decisive issue is the project's strict language boundary. A native engine needs window creation, input, GPU device access, presentation, audio devices, filesystem access and platform integration. Each capability must be reachable through Blood code without FFI or a non-Blood runtime implementation.

**Current conclusion: feasibility is unproven.** Proceed with a small, falsifiable Phase 0 prototype. Do not start the engine implementation yet.

## 2. What is confirmed upstream

From the official Blood repository and release material:

- Blood compiles to native code and WebAssembly.
- The language uses compile-time ownership checking and does not require a garbage collector or lifetime parameters.
- Structured concurrency and task APIs are part of the language/runtime ecosystem.
- Property-based tests and finite-model verification are available in the ecosystem.
- Blood includes packages for UI, audio, image processing, math and other application areas.
- Blood is explicitly early pre-alpha; backward compatibility is not promised before 1.0.
- Windows x86-64 support is experimental in the 0.x series.
- The latest release observed during this research is v0.0.30. The toolchain version must be rechecked before pinning it in this project.

Sources:
- https://github.com/anomalyco/blood
- https://github.com/anomalyco/blood/releases/tag/v0.0.30
- https://github.com/anomalyco/blood/blob/dev/docs/windows-bootstrap.md
- https://github.com/anomalyco/blood/blob/dev/docs/targets.md

## 3. Critical finding: upstream UI is not strict Blood-only

Blood's `pkg/ui` exposes a Blood API for native windows and GPU-rendered UI. However, its package manifest explicitly declares an `ffi` section and platform host sources:
- macOS: Objective-C / Metal host sources.
- Linux: C host sources, wgpu-native / Vulkan and desktop-system libraries.
- Windows: C host sources, Win32 and Direct3D 12.

The package README also instructs consumers to allow FFI.

Therefore:
- The UI API is written in Blood, but its native platform implementation is not exclusively Blood.
- Using `pkg/ui` would violate FLASHENGINE's current strict no-FFI / no-hidden-native-code policy.
- We may study its API design and rendering concepts, but cannot depend on it as an implementation dependency under the current rule.

Sources:
- https://github.com/anomalyco/blood/blob/dev/pkg/ui/README.md
- https://github.com/anomalyco/blood/blob/dev/pkg/ui/package.blood
- https://github.com/anomalyco/blood/blob/dev/pkg/ui/AGENTS.md

This distinction is a project gate, not a minor implementation detail.

## 4. Capability matrix

| Required capability | Upstream evidence | Strict Blood-only status |
|---|---|---|
| Native compilation | Official compiler and releases | Confirmed |
| Ownership / no GC | Language design and compiler | Confirmed, pre-alpha caveats |
| Tasks / concurrency | Language and standard packages | Confirmed; validate APIs locally |
| Unit/property tests | Blood test tooling and verify package | Confirmed |
| Native window | `pkg/ui` provides it through native FFI hosts | Not proven without FFI |
| Keyboard / pointer input | Exposed by `pkg/ui`; native host involved | Not proven without FFI |
| GPU device and swapchain | `pkg/ui` platform hosts use native backends | Not proven without FFI |
| Custom 2D/3D GPU rendering | UI internals demonstrate GPU work, not a public pure-Blood game-rendering API | Not proven |
| Audio device output | Audio package exists; inspect its manifest and host implementation | Not proven |
| Filesystem / process services | Standard system services exist | Verify exact capabilities and policy |
| Windows toolchain | v0.0.30 archive exists; Windows remains experimental | Available experimentally; local validation required |
| Cross-platform pure-Blood runtime | No evidence yet for all required host capabilities | Not proven |

A row marked "not proven" must not be described as impossible until the exact Blood capabilities have been inspected and tested. It must also not be described as supported.

## 5. Blood version policy

- Latest upstream release observed: `0.0.30`.
- Do not assume the previous conversation's proposed `0.0.26` is current.
- Test the exact compiler archive and checksum before use.
- Record `blood --version`, compiler checksum, OS, architecture and required tool versions in the Phase 0 evidence.
- Pin the toolchain only after the local smoke test passes.
- Because Blood is pre-alpha, compiler upgrades require an explicit migration and full regression run.

Official release:
https://github.com/anomalyco/blood/releases/tag/v0.0.30

## 6. Feasibility hypotheses

### H1 — A pure-Blood native window is possible

Pass only if a Blood program creates and owns an interactive native window without importing a package that declares FFI or native host sources.

### H2 — Pure-Blood input is possible

Pass only if keyboard and pointer events can be received and interpreted without native callbacks or foreign bindings.

### H3 — Pure-Blood GPU presentation is possible

Pass only if a Blood program can acquire a GPU device, create a render target, submit commands and present frames without FFI or a non-Blood platform implementation.

### H4 — Pure-Blood audio output is possible

Pass only if the program can open an audio output device and submit audio buffers under the same boundary.

### H5 — Core runtime performance is competitive enough to continue

Measure data structures, ECS update throughput, allocation behaviour and task scheduling against equivalent reference implementations. Do not infer engine performance from language marketing claims.

## 7. Phase 0 experiment order

1. Install and identify Blood v0.0.30 on the target Windows machine.
2. Build, test and run a minimal console program.
3. Inspect standard-library system capabilities and package manifests.
4. Attempt a window/input proof without FFI.
5. Attempt a GPU proof without FFI.
6. Attempt an audio-device proof without FFI.
7. Record exact failures, missing APIs and build requirements.
8. Run headless CPU and memory microbenchmarks only after compiler setup is stable.

The window and GPU tests are the critical path. If either requires forbidden native code, stop and report the blocker before scaffolding the engine.

## 8. Risks and mitigations

| Risk | Consequence | Mitigation |
|---|---|---|
| Pre-alpha language changes | API churn and broken builds | Pin compiler and record checksums |
| Ownership checker gaps | Safety assumptions may be invalid | Keep tests small; inspect security advisories |
| Windows experimental status | Toolchain instability | Verify on Windows early; preserve logs |
| Native host dependency | Strict constraint may block interactive runtime | Make it the first feasibility gate |
| No proven game-rendering API | Renderer scope may be much larger | Require GPU proof before architecture lock |
| Sparse ecosystem | More engine code must be written | Prototype only after host feasibility |

## 9. Decision

**Current decision: continue research and Phase 0 only.**

Do not claim that a full Blood-only native 2D + 3D engine is feasible yet. The compiler, ownership model and concurrency are promising; native windowing, input, GPU presentation and audio under the strict no-FFI rule remain the decisive unknowns.
