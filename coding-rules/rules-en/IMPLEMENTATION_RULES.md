# Implementation and Evolution Principles

> This file determines how implementation work is done. The goal is to deliver a verifiable, maintainable solution quickly without carrying obsolete behavior forward.

---

## 1. Clean Replacement; Git Handles Code Rollback

- When a new implementation replaces an old one, update all references, tests, and documentation in the same version, then delete the obsolete code.
- Do not retain backward-compatibility layers, old entry points, dual paths, deprecated branches, compatibility-only adapters, fallbacks, or migration code.
- Roll back through Git version snapshots, not by keeping old implementations in the codebase.
- Every accepted, usable version must have a clear Git commit. If a remote is configured and credentials are available, push that version. If no remote is available or pushing fails, report it explicitly.
- Never overwrite, mix in, or delete the user's unfinished work to create an automatic commit. Never commit secrets, credentials, or local environment files.
- Git only rolls back code. For a deployed project with destructive persistent-data changes, prepare and verify data backup and restore steps first; this is not a reason to retain old code or compatibility paths.

## 2. The Simplest Implementation for Current Requirements

- Choose the simplest implementation that satisfies current functionality, performance, and reliability requirements.
- Do not add abstraction, strategy, plugin, configuration, framework, or extension layers for hypothetical future needs.
- Extract abstractions or add complexity only when a real second use case, actual duplication, or a measured bottleneck exists.
- Base performance optimization on real load, benchmarks, or a reproducible bottleneck; do not optimize preemptively.

## 3. Build the Minimum End-to-End Version First

- Implement the thinnest genuinely usable end-to-end path first: input → core processing → output.
- Validate the happy path first, then add error handling, permissions, concurrency, performance, and experience improvements according to real risk.
- Do not tear down working code that still meets the goal to make room for unfinished complexity.
- Every increment must leave the system runnable and verifiable. Disconnected frameworks, empty modules, and placeholder configuration do not count as progress.

## 4. Modularity and Separation of Concerns

- Divide modules by stable responsibility so business logic, external adapters, persistence, and UI have clear boundaries.
- Modularity exists to improve understanding, testing, and replacement—not to maximize file or layer count.
- A small cohesive implementation may stay in one module; split only when responsibilities or reasons to change differ.

## 5. Prefer Mature Dependencies

- Prefer actively maintained, well-documented libraries that have broad community or industry validation.
- Do not reimplement a capability already provided by the standard library or existing project dependencies.
- Before building a custom solution, confirm that mature alternatives fail a key requirement and record the specific gap.
- Before adding a dependency, check maintenance status, license, security history, bundle or runtime cost, and compatibility with the existing stack.

## 6. Inventory Local and Project Capabilities First

Before writing code or adding a dependency, inspect:

1. Project manifests, lockfiles, build scripts, and existing wrappers.
2. Runtimes, CLIs, SDKs, and libraries already installed locally.
3. Whether the repository already contains the same or a similar capability.
4. Add a package or write a new implementation only after existing capabilities prove insufficient.

Add dependencies through the project's package manager and update its lockfile; never fabricate dependency state manually.

## 7. Choose the Evolution Strategy by Project Type

### Personal Local Projects

- When the cost is proportionate, a durable long-term architecture may be chosen up front to avoid a clearly foreseeable full rewrite.
- “Long-term” does not mean prebuilding future features; the simplest-implementation and real-requirement rules still apply.

### Projects Intended for Deployment

- Deliver the minimum end-to-end implementation that meets the release baseline first, then evolve using real user, load, and operational evidence.
- The first version includes only the security, data, authorization, observability, and recovery capabilities required for the current release; do not prebuild an unvalidated scale architecture.
- Evolution must preserve the verified core path, and architectural changes must be triggered by real constraints.

## 8. Reuse Mature Products and Proven Patterns

- Before non-trivial implementation, inspect how mature products handle the interaction, data flow, and failures, and read the official recommended patterns for relevant libraries or platforms.
- Prefer proven patterns that match current constraints; do not invent protocols, infrastructure, or general-purpose mechanisms from scratch.
- Pattern reuse does not mean copying an entire feature: implement only the minimum required and respect licenses and intellectual property.
- Simple tasks such as typo fixes or local style changes do not require additional research.

---

## Decision Order

When multiple options are viable, choose in this order:

1. Meet the current real requirement and acceptance criteria.
2. Reuse existing project capabilities and mature patterns.
3. Produce the minimum runnable end-to-end path.
4. Keep responsibility boundaries clear.
5. Add complexity only when real evidence requires it.
