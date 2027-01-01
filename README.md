# FLASHENGINE

**A 2D + 3D game engine research project, with Blood as its only implementation language.**

FLASHENGINE explores whether a complete native game engine can be built with Blood while keeping the engine implementation entirely in Blood.

> [!IMPORTANT]
> This repository is in the research / feasibility phase. No engine capability is considered implemented until it has a reproducible test and evidence.
>
> The strict project constraint is **Blood-only**: no C, C++, Rust, C#, Objective-C, JavaScript, native FFI, or hidden native implementation in engine-owned code. Any dependency whose implementation crosses this boundary is excluded unless the project owner explicitly changes this rule.

## Project goals

- 2D and 3D runtime.
- Native executable output.
- Explicit memory ownership; no garbage collector.
- Data-oriented ECS and predictable frame scheduling.
- Rendering, physics, animation, audio, input, assets, editor and profiling.
- Automated correctness, stress and performance tests.
- Evidence-based architecture decisions and benchmark history.

## Current status

**Phase 0 — Feasibility research.** The first blocker to resolve is whether pure Blood can create an interactive native window, receive input and access a GPU without FFI or a non-Blood host layer.

Blood's own `pkg/ui` is useful reference material, but its package manifest declares native FFI and platform host sources (Objective-C on macOS, C on Linux and Windows). It therefore does **not** satisfy the current strict Blood-only rule.

## Repository map

- `AGENTS.md` — mandatory rules for every AI agent and contributor.
- `docs/CHAT_CONTINUITY_PROMPT.md` — reusable prompt for continuing FLASHENGINE work in a new ChatGPT conversation.
- `docs/DECISIONS.md` — accepted, rejected, provisional, and open project decisions.
- `docs/QUALITY_STANDARDS.md` — architecture, code quality, dependencies, testing, performance, and evidence standards.
- `docs/RESEARCH.md` — Blood capability research and feasibility findings.
- `docs/ARCHITECTURE.md` — proposed engine architecture and boundaries; not approved for implementation until feasibility passes.
- `docs/BENCHMARK_PLAN.md` — benchmark methodology and acceptance criteria.
- `docs/ROADMAP.md` — phases, gates and deliverables.
- `benchmarks/` — benchmark cases and machine-readable results (to be added after feasibility).
- `engine/` — engine source (not created until Phase 0 passes).

## Non-goals for Phase 0

- Do not scaffold empty engine modules.
- Do not claim FPS, memory or rendering performance without measurements.
- Do not add FFI to make a failing proof-of-concept pass.
- Do not choose a renderer backend before the pure-Blood access path is demonstrated.

## Getting started

Read the project rules first, then the technical documents:

1. [Agent and contributor rules](AGENTS.md)
2. [Decision log](docs/DECISIONS.md)
3. [Quality and engineering standards](docs/QUALITY_STANDARDS.md)
4. [Research](docs/RESEARCH.md)
5. [Architecture proposal](docs/ARCHITECTURE.md)
6. [Benchmark plan](docs/BENCHMARK_PLAN.md)
7. [Roadmap](docs/ROADMAP.md)

The Blood compiler version must be verified on the target development machine before a project toolchain pin or executable prototype is committed.

## Decision and completion policy

A phase advances only when its exit criteria are met, tests are repeatable, limitations are documented, and evidence is committed. Accepted or rejected decisions cannot be silently changed. If the strict language constraint makes a required platform capability impossible, stop and report the blocker rather than silently weakening the constraint.

A task is not complete merely because code was written or compiled. Its acceptance criteria, required tests, documentation, and evidence must all be satisfied.
