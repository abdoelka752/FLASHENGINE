# FLASHENGINE Roadmap

**Current phase:** Phase 0 — Blood-only feasibility.  
**Status:** In progress (research documented; local prototypes not yet run).

## Phase 0 — Feasibility and toolchain

### Work
- [x] Create project repository and initial research documents.
- [x] Verify repository permissions and default branch.
- [x] Inspect official Blood release and platform documentation.
- [x] Identify native FFI inside upstream `pkg/ui`.
- [ ] Install Blood on the target Windows machine.
- [ ] Verify compiler version and checksum.
- [ ] Build, test and run a minimal Blood program.
- [ ] Inspect Blood standard-library host services and package manifests.
- [ ] Prove native window creation without FFI.
- [ ] Prove keyboard and pointer input without FFI.
- [ ] Prove GPU device access and frame presentation without FFI.
- [ ] Prove audio output without FFI or document blocker.
- [ ] Record a signed-off feasibility decision.

### Exit criteria
The strict Blood-only path must demonstrate an interactive window, input, GPU presentation and clean shutdown without native FFI or hidden native host code. Audio is a required engine capability and must also have a credible path before production architecture is locked.

If a critical path requires forbidden native code, stop and ask the owner whether to retain the strict constraint or revise the project scope. Do not change the rule unilaterally.

## Phase 1 — Core runtime foundation

**Starts only after Phase 0 passes.**

- [ ] Blood workspace and toolchain pin.
- [ ] Error and logging model.
- [ ] Math primitives and tests.
- [ ] Entity IDs and component storage prototype.
- [ ] ECS storage comparison.
- [ ] World and transform hierarchy.
- [ ] Deterministic event queues.
- [ ] Core benchmark harness.

Deliverable: tested, headless engine core with baseline metrics.

## Phase 2 — Platform and rendering foundation

- [ ] Pure-Blood platform services.
- [ ] Window and input lifecycle.
- [ ] GPU resource ownership.
- [ ] Shader/program compilation path.
- [ ] First triangle.
- [ ] Texture upload and display.
- [ ] Frame pacing and resize handling.
- [ ] CPU/GPU profiling.

Deliverable: interactive rendering proof with no forbidden implementation.

## Phase 3 — 2D runtime

- [ ] 2D camera and coordinate system.
- [ ] Sprite and texture resources.
- [ ] Sorting and batching.
- [ ] Tilemaps.
- [ ] 2D animation.
- [ ] 2D collision and physics.
- [ ] Particle system.
- [ ] 2D benchmark scenes.

Deliverable: small playable 2D game.

## Phase 4 — 3D runtime

- [ ] Mesh and index resources.
- [ ] 3D camera and transforms.
- [ ] Material and shader system.
- [ ] Depth and visibility.
- [ ] Forward renderer baseline.
- [ ] Instancing and frustum culling.
- [ ] Lighting and shadows.
- [ ] 3D physics.
- [ ] Skeletal animation.
- [ ] 3D benchmark scenes.

Deliverable: small playable 3D game.

## Phase 5 — Editor and asset pipeline

- [ ] Project and scene serialization.
- [ ] Asset import and cache.
- [ ] Scene hierarchy.
- [ ] Inspector.
- [ ] Viewport and gizmos.
- [ ] Play / pause / step.
- [ ] Undo / redo.
- [ ] Profiler and debug overlays.

Deliverable: editor capable of authoring and running both 2D and 3D scenes.

## Phase 6 — Production hardening

- [ ] Build/export pipeline.
- [ ] Resource lifetime and leak tests.
- [ ] Crash diagnostics.
- [ ] Performance regression tracking.
- [ ] Cross-platform validation.
- [ ] Documentation and sample projects.
- [ ] Versioning and compatibility policy.

Deliverable: first stable public alpha, only if platform and language constraints remain satisfied.

## Working rule

Do not mark a task complete without a commit, passing tests and evidence. Update this roadmap after each phase gate. Keep the active work focused on the earliest incomplete gate.
