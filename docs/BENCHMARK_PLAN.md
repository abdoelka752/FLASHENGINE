# FLASHENGINE Benchmark Plan

**Status:** Specification only; no benchmark results exist yet.  
**Purpose:** Establish reproducible baselines before engine optimization.

## 1. Rules

- Never publish invented or estimated measurements as results.
- Compare equivalent algorithms and workloads.
- Use optimized builds for performance measurements.
- Keep correctness tests separate from throughput tests.
- Warm up before timed samples.
- Run multiple independent samples and report distributions.
- Record machine, OS, compiler, compiler flags, power mode and background load.
- Keep raw output as JSON or CSV in versioned result folders.
- A benchmark change must explain whether the workload or harness changed.

## 2. Environment manifest

Every run must record:

| Field | Description |
|---|---|
| engine_commit | Git commit SHA |
| blood_version | Exact `blood --version` output |
| blood_checksum | Compiler archive SHA-256 |
| os | OS edition and build |
| architecture | CPU architecture |
| cpu | Model, cores and threads |
| gpu | Model and driver |
| memory | RAM capacity and speed if known |
| build_mode | debug / optimized |
| compiler_flags | Exact flags |
| resolution | For rendering tests |
| power_mode | OS power profile |
| timestamp_utc | Run timestamp |

## 3. Metrics

### CPU
- Median, p95 and p99 duration.
- Operations per second.
- Frame preparation time.
- Task scheduling and synchronization overhead.

### Memory
- Peak resident memory where available.
- Allocated bytes and allocation count where measurable.
- Retained bytes after scene unload.
- Resource count and lifetime.
- Fragmentation only where the allocator exposes a reliable metric.

### Rendering
- CPU frame time.
- GPU frame time (only if a reliable timer query is available).
- Frames per second.
- Draw/dispatch count.
- Visible and submitted object counts.
- Buffer and texture memory.
- Present wait / frame pacing time.

### Physics
- Step duration.
- Candidate pairs.
- Actual contacts.
- Solver iterations.
- Bodies and constraints processed.

### Stability
- Crashes.
- Failed assertions.
- Leak reports.
- Determinism mismatches.
- Resource leaks after repeated load/unload.

## 4. Benchmark suites

### A. Language and core microbenchmarks

| Case | Workload |
|---|---|
| integer arithmetic | fixed deterministic loop |
| vector math | 2D and 3D transforms |
| matrix math | matrix multiply and inversion |
| memory | arena/pool allocation and reset |
| collections | append, lookup, iteration, removal |
| sorting | deterministic numeric and render-key sorts |
| tasks | serial vs parallel task execution |

### B. ECS

Entity counts:
- 1,000
- 10,000
- 100,000
- 1,000,000 (only if memory and runtime remain stable)

Operations:
- create and destroy;
- add/remove component;
- iterate one component;
- query two and three components;
- update transforms;
- structural changes during deferred command playback.

Compare sparse-set and packed/archetype candidates using the same workload and data.

### C. 2D rendering

Scene scales:
- 1,000 / 10,000 / 50,000 / 100,000 sprites.
- 1,000 / 10,000 particles.
- tilemap scenes with increasing visible chunk counts.
- texture changes and material changes to stress batching.

Record resolution, texture size, blend mode, sort mode, camera visibility and GPU model. Report CPU and GPU frame time separately where possible.

### D. 3D rendering

Scene scales:
- 100 / 1,000 / 10,000 mesh instances.
- 100K / 1M / 5M visible triangles.
- 1 / 10 / 100 lights.
- shadow on/off.
- instancing on/off.
- frustum culling on/off.

Keep shader complexity and material count controlled. Do not compare different visual quality settings as if they were equivalent.

### E. Physics

- 2D and 3D broadphase stress.
- sparse and dense collision scenes.
- static vs dynamic body mixes.
- contact solver iteration sweep.
- CCD on/off.
- deterministic fixed-step replay.

Body counts should scale from 100 to 1,000, 10,000 and beyond only while correctness remains valid.

### F. Asset and scene loading

- cold and warm asset load.
- scene serialization/deserialization.
- repeated scene transitions.
- async load throughput.
- peak memory during import and load.
- unload and retained-resource checks.

## 5. Comparison policy

Potential reference implementations:
- C++ and Rust may be used only as external benchmark reference programs, never as FLASHENGINE runtime or engine dependencies.
- Reference code must implement the same algorithm, data layout and workload.
- Compare release configurations and document compiler versions.
- Report absolute results and ratios; do not cherry-pick a single favorable run.

If the project owner interprets Blood-only to prohibit even external reference benchmark programs, omit those comparisons and retain Blood self-baselines.

## 6. Sampling protocol

Initial protocol:
1. Run correctness validation.
2. Run one untimed warm-up.
3. Run at least 20 timed samples for microbenchmarks.
4. Run at least 10 timed samples for longer integration workloads.
5. Report median, p95, min and max.
6. Repeat the complete run at least twice after a clean process start.
7. Investigate outliers; do not silently discard them.
8. Save raw data and the exact command line.

For long-running frame tests, report a stable capture window after warm-up and include frame-time percentiles, not FPS average alone.

## 7. Initial acceptance targets

These are proposed targets for later hardware-specific profiles, not current results or guarantees.

- 60 FPS frame budget: 16.67 ms.
- 120 FPS frame budget: 8.33 ms.
- ECS 100K transform update: establish a baseline first; set a target only after the algorithm and hardware are fixed.
- No correctness regressions at any tested entity count.
- No confirmed resource leaks after repeated scene load/unload.
- Stable frame pacing under the defined reference scene.

Do not set arbitrary microsecond targets before a working harness and baseline exist.

## 8. Result schema

A result record should contain:
- suite and case;
- commit and compiler identity;
- machine manifest;
- workload parameters;
- warm-up and sample count;
- raw sample durations;
- median / p95 / p99;
- memory metrics;
- correctness status;
- output artifact paths;
- notes and known limitations.

Suggested paths:
- `benchmarks/results/<date>/<machine>/<suite>.json`
- `benchmarks/results/<date>/<machine>/summary.md`

## 9. Benchmark gate

No optimization is accepted solely because code appears faster. It must:
1. pass correctness tests;
2. improve a repeatable metric or reduce a documented cost;
3. avoid material regressions elsewhere;
4. include before/after raw data;
5. state the workload and hardware limits.
