# 0001. One managed project per instance

- Status: accepted
- Date: 2026-11-27

## Context

OpenSpec keeps one `openspec/specs/` tree per root, organized by capability.
Several unrelated products in one root would mix their capabilities and make
specs ambiguous.

## Decision

A mop instance manages **one** product. The product can have any number of
variants (branches, forks, related repositories). To manage another product,
create another instance from the template.

## Consequences

- Specs and knowledge stay unambiguous; capability names do not need product
  prefixes.
- Access control is per product: each instance can have its own visibility and
  members.
- Shared knowledge between products is not automatic. OpenSpec "stores"
  (beta at the time of writing) may cover that later.
