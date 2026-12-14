---
title: "ADR-0001: Independent River Raid project"
status: Accepted
date: "2026-12-10"
authors: "Project owner"
tags: [architecture, decision, godot]
supersedes: ""
superseded_by: ""
---

# ADR-0001: Independent River Raid project

## Status
Accepted for repository separation and starting baseline; orientation, parity and release open.

## Context
Collection becomes reference and future bundle. Each game develops independently with faithful gameplay.

## Decision
Use standalone classic prototype only; Godot 4.7.2 stable, typed GDScript, GL Compatibility, ARM64. Latest supported stable policy with verified migrations. Root native manifests, src, tests, scripts and destination template docs. GitFlow and central CI cycle policy. No literal proprietary code translation.

## Consequences
Independent iteration; new repo validation and future bundle integration contract required.

## Alternatives Considered
Continue prior collection implementation (not selected); literal source copy (not authorized); immediate art redesign (deferred).

## Implementation Notes
Preserve model, adapt paths, validate CI before acceptance. No release or merge assumed.

## References
[Baseline](https://github.com/pitinga/game-retro-arcade-mobile/tree/f2bc01277722504735d34b2a203dd77b42e67063/prototypes/g01-classic) · [Historical references](../specifications/historical-references.md).
