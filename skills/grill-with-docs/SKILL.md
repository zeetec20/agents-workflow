---
name: grill-with-docs
description: "A relentless interview to sharpen a plan or design, which also creates docs (ADR's and glossary) as we go."
---

User-invoked entry point (upstream: mattpocock/skills, skills/engineering/grill-with-docs). Read `skill://grilling` and `skill://domain-modeling`, then run the grilling interview while applying the domain-modeling discipline inline: challenge and sharpen terms against the project's `GLOSSARY.md`, update the glossary the moment a term resolves, and offer an ADR (only when all three gates pass: hard to reverse, surprising without context, real trade-off). Stateful: writes `GLOSSARY.md` at the repo root (or per-context when `GLOSSARY-MAP.md` exists) and ADRs under `docs/adr/`, both lazily.
