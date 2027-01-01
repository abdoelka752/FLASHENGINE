# FLASHENGINE — Product Vision & Design Plan

**Status:** Proposed vision and design-planning baseline.  
**Approval:** Not yet approved as a frozen product or implementation specification.  
**Scope:** Product direction, user experience, component design, library boundaries, and planning sequence.  
**Implementation constraint:** Blood-only engine implementation; no native FFI or hidden non-Blood runtime code.

This document preserves the ideas discussed for FLASHENGINE. It is a design brief, not authorization to start implementation or bypass the existing Phase 0 feasibility gate.

## 1. Product direction

FLASHENGINE is intended to be a 2D + 3D game engine combining approachability with professional control. The goal is not simply to reproduce Unity, Godot, or Unreal feature lists. The proposed differentiator is a cohesive, explainable workflow in which the engine's tools share one understanding of the project.

**Proposed product idea:** an engine that helps developers understand what is in their game, how it behaves, why a value or state changed, and how to diagnose and correct problems.

Proposed positioning:

> **FLASHENGINE — Understand. Build. Trace. Control.**  
> An explainable, AI-native game engine.

This positioning remains a proposal until the owner approves it.

## 2. Proposed differentiating capabilities

These are candidate capabilities, not approved implementation commitments.

### 2.1 Unified Game / Project Model

A canonical representation of the project should be shared by the Scene Editor, Inspector, visual logic tools, code tools, debugger, and AI assistant.

Candidate model concepts:
- Entities and components.
- Systems and their read/write responsibilities.
- Scenes, hierarchies, and relationships.
- Events and connections.
- Assets and resource dependencies.
- Types, properties, and behavior definitions.

The intent is to avoid separate tools maintaining conflicting representations of the same game object or behavior.

### 2.2 Causal Debugger

A developer should be able to investigate why a value or state changed and inspect the chain of causes.

Illustrative example: Player Velocity Y changed because a jump action was accepted, which was enabled by a buffered input and a grounded-state check.

Potential requirements:
- Track relevant writes, events, and system execution.
- Show the source and sequence that produced a change.
- Explain dependencies without inventing causes.
- Allow filtering by entity, component, property, system, and frame.
- Keep tracing overhead measurable and controllable.

### 2.3 Deterministic / Time-Travel Debugging

A later capability could allow developers to rewind a bounded number of simulation ticks, inspect state, and replay a sequence.

Prerequisites may include deterministic simulation, controlled random seeds, snapshots, event/input logs, and explicit handling of external side effects. Feasibility and cost must be researched before committing to this feature.

### 2.4 One Behavior, Multiple Views

A behavior should ideally be inspectable through multiple synchronized views:
- Blood source code.
- Typed visual graph.
- Inspector/property view.
- Runtime trace.

These should be views of the same underlying behavior/project model, not independent implementations that drift apart. The exact authoring model remains open for design.

### 2.5 Progressive Complexity

The proposed user experience should support beginners and advanced developers without creating separate incompatible workflows. The same underlying project can expose simple controls first and reveal deeper technical controls when needed.

### 2.6 AI with Engineering Discipline

AI should work against the structured project model and repository rules, not make arbitrary unreviewed edits.

Proposed workflow:
1. Understand the requested task and constraints.
2. Inspect the project and existing implementation.
3. Search for existing functionality and authoritative documentation.
4. Present a scoped plan and risks.
5. Wait for approval where required.
6. Make only the approved change.
7. Run relevant checks and tests.
8. Report evidence, limitations, and documentation updates.

The project model, compiler, tests, and runtime evidence remain the source of truth. AI output is not proof that something works.

## 3. Proposed editor experience

The editor should be designed before implementation. This is a conceptual workspace, not a final screen specification.

Candidate workspace areas:
- **Scene View / Viewport:** build and inspect the game world.
- **Hierarchy:** browse entities and parent-child relationships.
- **Inspector:** inspect and edit selected entity properties and components.
- **Asset Browser:** browse imported and source assets.
- **Logic / Node Editor:** create or inspect visual behavior.
- **Code Editor:** edit Blood scripts and related source.
- **Debugger / Profiler:** inspect runtime state, events, causal traces, and performance.
- **AI Assistant:** understand the current project context and propose controlled actions.

Design work must define panel behavior, layout resizing, selection synchronization, keyboard navigation, tooltips, accessibility, visual hierarchy, 2D/3D workflows, and beginner-to-advanced complexity.

The final layout and interaction model remain open until reviewed as visual designs and tested as workflows.

## 4. Proposed component and system catalogue

The following is an initial catalogue for design research. It is not a finalized API or a commitment that every item will be implemented.

| Area | Candidate components / systems | Main design questions |
|---|---|---|
| Core | Entity, Component, System, Scene, Resource | Ownership, lifecycle, IDs, serialization |
| World | Transform, hierarchy, world state | Local/world space, propagation, cycles |
| Rendering | Sprite, Mesh, Material, Light | Resource lifetime, batching, render submission |
| Camera | Camera2D, Camera3D, projection | Coordinate conventions, projection, viewport |
| Physics | Rigidbody2D/3D, Collider2D/3D, constraints | Fixed timestep, collision, solver stability |
| Input | Keyboard, pointer, gamepad, action maps | Sampling, event order, rebinding |
| Animation | Clips, state machines, skeletons | Evaluation, blending, determinism |
| Audio | Source, listener, buses | Device access, mixing, spatial audio |
| Gameplay | Scripts, behaviors, events | Lifecycle, type safety, execution model |
| Assets | Textures, meshes, audio, materials | Import, caching, IDs, streaming |
| Diagnostics | Logs, traces, profiler, causal debugger | Accuracy, overhead, evidence |

Every component specification must explain: purpose, responsibilities, non-responsibilities, data model, lifecycle, API, dependencies, ownership, performance characteristics, failure cases, and verification criteria.

## 5. Proposed library boundaries

Candidate libraries and subsystem boundaries:

1. **Core / Platform Foundation** — errors, logging, IDs, collections, clocks, resource lifecycle, and verified platform capabilities.
2. **Math** — vectors, matrices, quaternions, transforms, bounds, intersections, and numerical tests.
3. **World / ECS** — entities, component storage, queries, systems, scenes, and hierarchy.
4. **Camera** — view transforms, projection, viewport mapping, and camera controls.
5. **Rendering / Graphics** — GPU-facing resource model, shaders/programs, render passes, 2D and 3D rendering.
6. **Physics** — collision detection, rigid bodies, constraints, solvers, and physics events.
7. **Input** — keyboard, pointer, controller, action mapping, and input state.
8. **Animation** — clips, timelines, state machines, blending, and skeletal animation.
9. **Audio** — output, mixing, sources, listeners, and spatial audio, only after a credible compliant platform path is proven.
10. **Assets / Serialization** — import, metadata, stable identifiers, cache, project and scene persistence.
11. **Diagnostics** — logging, tracing, profiling, causal debugging, and later deterministic replay.
12. **Editor / Tools** — scene editor, inspector, hierarchy, asset browser, visual logic, code editing, and project tools.

These boundaries are provisional. Actual dependency direction, package structure, APIs, and implementation order must be derived from research and validated against Blood's real capabilities.

## 6. Performance and implementation principles

- The engine implementation must remain entirely in Blood under the current accepted project rule.
- Do not assume a Blood-facing package is Blood-only; inspect manifests and transitive runtime implementation.
- Prefer data-oriented and cache-aware designs for measured hot paths where Blood supports them.
- Make ownership, resource lifetime, scheduling, and error behavior explicit.
- Avoid unnecessary per-frame allocations, hidden work, duplicate representations, and uncontrolled global state.
- Use fixed-step simulation where required for physics and reproducibility.
- Measure before optimizing; publish reproducible benchmarks and machine/toolchain details.
- Do not claim performance or platform support without repeatable evidence.
- Do not create runtime scaffolding before the existing Phase 0 gate passes.

## 7. Planning sequence — proposed, not yet the execution roadmap

The intended planning sequence is:

1. **Product definition:** target users, product promise, workflows, differentiators, non-goals.
2. **Visual and interaction design:** editor screens, layout, navigation, selection, editing, debugging workflows.
3. **Component specifications:** responsibilities, data, lifecycle, APIs, dependencies, edge cases.
4. **Library and architecture design:** module boundaries, dependency graph, ownership, data flow, runtime scheduling.
5. **Technical research and feasibility:** verify Blood language/compiler capabilities, platform access, GPU, window, input, audio, and dependency compliance.
6. **Performance design:** identify hot paths, complexity targets, memory strategy, benchmark methodology.
7. **Implementation roadmap:** order work from low-level foundations to high-level systems, with deliverables, tests, risks, and phase gates.
8. **Implementation:** only after relevant design approval and the existing feasibility gate.
9. **Verification and iteration:** tests, benchmarks, example projects, evidence, and documentation.

This sequence is a design/planning workflow. It does not supersede the current docs/ROADMAP.md or the accepted Phase 0 stop condition.

## 8. Required design deliverables before the implementation roadmap

The first design phase should produce:
- Product brief: users, goals, differentiators, non-goals.
- User workflow maps for creating, running, debugging, and packaging a project.
- Editor information architecture and screen inventory.
- Reviewed visual mockups for the main editor screens.
- Component catalogue with responsibility boundaries.
- Library/module map and dependency direction.
- Initial Project Model specification.
- Initial API design examples, clearly marked conceptual until verified against Blood.
- Performance and memory requirements with measurable targets where evidence permits.
- Risk register, open questions, and alternatives.
- Review record identifying what the owner accepted, rejected, or left open.

## 9. Constraints and unresolved questions

The following remain governed by the existing repository decisions and must not be silently changed:
- Phase 0 Blood-only feasibility must pass before runtime implementation.
- No native FFI or hidden native platform implementation.
- Upstream Blood pkg/ui remains excluded while its implementation violates the accepted boundary.
- Architecture and proposed features remain provisional until validated and approved.

Open product/design questions include:
- Exact target user groups and default complexity level.
- Final editor layout and interaction patterns.
- Whether visual logic is a first-class authoring mode, an optional view, or both.
- Exact schema and ownership model for the Unified Project Model.
- Which debugger capabilities belong in the first usable release.
- Supported platforms and hardware tiers.
- Measurable performance targets and benchmark hardware.
- Which features are essential for the first vertical slice versus later releases.

## 10. Immediate next step

Begin **Phase 1: Product Design**, without implementing engine runtime code.

Work through the product brief, user workflows, editor screen designs, component catalogue, and library boundaries. Present design alternatives and trade-offs for owner review. Once the design is reviewed and approved, create a detailed implementation roadmap that starts from the lowest validated foundation and proceeds toward the complete engine.

**No feature in this document is considered approved for implementation merely because it appears here.**
