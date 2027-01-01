# FLASHENGINE Architecture Proposal

**Status:** Proposed architecture; not approved for implementation until Phase 0 passes.  
**Target:** Native 2D + 3D engine.  
**Implementation boundary:** Blood-only, no FFI or hidden native host code.

## 1. Design principles

1. Blood is the only implementation language.
2. No engine subsystem may conceal native code behind a Blood facade.
3. Separate platform services from engine policy.
4. Prefer data-oriented storage in performance-critical runtime systems.
5. Keep editor, runtime and asset tools separable.
6. Use fixed-step simulation where determinism matters.
7. Make ownership and resource lifetime explicit.
8. Measure before optimizing.
9. Do not freeze APIs while Blood is pre-alpha.
10. Architecture remains provisional until the platform feasibility gate passes.

## 2. Proposed high-level layers

```text
+------------------------------------------------------+
|                    FLASH EDITOR                      |
| Scene | Inspector | Hierarchy | Assets | Profiler    |
+------------------------------------------------------+
|                  ENGINE RUNTIME                      |
| Game Loop | World | Scene | Events | Serialization   |
+-------------------------+----------------------------+
|       2D SYSTEMS        |        3D SYSTEMS           |
| Sprite | Tilemap        | Mesh | Camera | Materials   |
| 2D Animation | Physics  | 3D Animation | Physics      |
+-------------------------+----------------------------+
|                   SHARED SYSTEMS                     |
| ECS | Math | Memory | Jobs | Input | Audio | Assets   |
+------------------------------------------------------+
|             PURE-BLOOD PLATFORM SERVICES             |
| Window | Input Events | GPU | Audio Device | Files    |
+------------------------------------------------------+
|                   BLOOD RUNTIME                      |
+------------------------------------------------------+
```

The bottom platform layer is currently an unresolved requirement. It must not be implemented through native FFI under the present project rule.

## 3. Module responsibilities

| Module | Responsibility | Key design concern |
|---|---|---|
| core | errors, logging, IDs, assertions | no hidden global mutable state |
| math | vectors, matrices, quaternions, bounds | numerical correctness and SIMD options |
| memory | arenas, pools, frame scratch | align with Blood ownership model |
| ecs | entities, component stores, queries | cache locality and stable handles |
| world | scenes, transforms, hierarchy | transform propagation and cycles |
| events | typed events and queues | ordering and allocation control |
| jobs | task graph and scheduling | structured concurrency and cancellation |
| platform | window, input, clock, files, GPU, audio | pure-Blood feasibility blocker |
| graphics | resources, render graph, 2D/3D passes | GPU API access and lifetime |
| renderer2d | sprites, tiles, particles, 2D camera | batching and sorting |
| renderer3d | meshes, materials, lighting, shadows | pipeline and resource design |
| physics | broadphase, narrowphase, solver | fixed timestep and stability |
| animation | clips, skeletons, state machines | blending and evaluation cost |
| audio | voices, buses, spatialization | device access and real-time constraints |
| assets | import, metadata, cache, streaming | stable IDs and hot reload |
| runtime | lifecycle, fixed/update/render phases | deterministic ordering |
| editor | scene tools, inspector, gizmos | must not contaminate runtime |
| profiler | CPU, GPU, memory and system traces | low-overhead instrumentation |

## 4. ECS proposal

Start with a generational entity identifier:

- Entity ID = index + generation.
- Components stored independently by component type.
- Systems declare the component sets they read and write.
- Queries should avoid per-entity heap allocation.
- Structural changes should be deferred or staged during iteration.
- Entity destruction must invalidate stale handles.

Prototype and benchmark at least:
- Sparse-set storage.
- Dense packed storage / archetype-oriented storage.

Do not select an ECS storage model until Blood's collection, ownership and mutation APIs are validated and benchmarks exist.

## 5. Frame scheduling proposal

The eventual runtime loop should conceptually separate:

1. Platform/event collection.
2. Input state update.
3. Fixed simulation ticks.
4. Gameplay/system update.
5. Transform propagation.
6. Visibility and render preparation.
7. Render submission.
8. Audio update.
9. Present and frame pacing.

Physics should use a fixed timestep with an accumulator. Rendering may interpolate between the previous and current simulation states. Clamp catch-up work to prevent a spiral of death; record dropped/capped simulation time.

This is a conceptual schedule, not executable Blood code.

## 6. Rendering proposal

### 2D path

- Camera and coordinate transforms.
- Sprite and texture resources.
- Texture atlas metadata.
- Stable render sorting.
- Batch construction.
- Tilemap chunking.
- Particle buffers.
- Optional 2D lights and normal maps.

### 3D path

- Mesh and index buffers.
- Camera and frustum.
- Material and shader descriptions.
- Depth pre-pass where justified.
- Forward renderer as the first simple baseline.
- Instancing and visibility culling.
- PBR materials and image-based lighting later.
- Shadows after baseline correctness.
- Deferred rendering only if measured requirements justify it.

### Render graph

Represent passes and resource dependencies explicitly. Begin with a simple ordered pass list; introduce a graph compiler only when resource hazards and pass scheduling justify it.

### Backend policy

No backend (Vulkan, Direct3D, Metal, OpenGL or WebGPU) is selected yet. Each candidate must be proven reachable from pure Blood without FFI. A backend that needs native C bindings is disallowed under the current constraint.

## 7. Physics proposal

Separate 2D and 3D collision geometry but share mathematical utilities where appropriate.

Stages:
1. Broadphase candidate generation.
2. Narrowphase contact generation.
3. Contact and constraint solving.
4. Velocity integration.
5. Position correction.
6. Event generation.

Use fixed-step simulation. Validate against analytic cases and regression scenes before performance tuning.

## 8. Memory and resource lifetime

Potential allocation strategies:
- Long-lived resource arenas.
- Per-frame scratch arena.
- Object pools for stable high-frequency objects.
- Explicit resource handles with generations.
- Deferred destruction after GPU work completes.

These are candidate designs only. Blood's actual ownership and allocator APIs must be inspected before selecting one. Do not implement unsafe raw-pointer allocators to imitate C++ patterns.

## 9. Asset pipeline

Proposed stages:
1. Discover source assets.
2. Validate format and metadata.
3. Import to an engine-owned intermediate representation.
4. Assign stable asset identifiers.
5. Cache derived data.
6. Load asynchronously.
7. Track references and unload safely.

Initial formats should be selected only after inspecting Blood's image/audio/serialization packages and checking their native dependencies.

## 10. Editor and runtime boundary

The editor should use the same scene and asset model as the runtime but remain a separate application target. Editor-only state (selection, gizmos, panels, undo history) must not leak into runtime builds.

No editor implementation begins until the pure-Blood window/input/GPU gate passes. Upstream `pkg/ui` is currently excluded because it declares native FFI.

## 11. Error handling and observability

Every subsystem should expose:
- structured error values;
- useful context and source IDs;
- deterministic test seams;
- counters and timings;
- explicit lifecycle state.

Performance instrumentation must be optional or low-overhead in release builds.

## 12. Architecture decision records

Material decisions should be recorded under `docs/decisions/` with:
- context;
- constraints;
- alternatives;
- decision;
- consequences;
- evidence;
- revisit conditions.

First required decision: whether a pure-Blood platform layer is technically possible on the target OS.
