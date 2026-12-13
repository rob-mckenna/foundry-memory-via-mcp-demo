# Squad Team

> foundry-memory-via-mcp-demo

## Coordinator

| Name | Role | Notes |
|------|------|-------|
| Squad | Coordinator | Routes work, enforces handoffs and reviewer gates. |

## Members

| Name | Role | Charter | Status |
|------|------|---------|--------|
| architect | Architecture and Gate 0 Owner | .squad\agents\architect\charter.md | Active |
| terraform | Infrastructure Engineer | .squad\agents\terraform\charter.md | Active |
| mcp | MCP and Memory Engineer | .squad\agents\mcp\charter.md | Active |
| agent-demo | Prompt Agent and Demo Engineer | .squad\agents\agent-demo\charter.md | Active |
| tester | Acceptance and Evaluation Engineer | .squad\agents\tester\charter.md | Active |
| Scribe | Decision Merger | .squad\agents\scribe\charter.md | Active |
| Ralph | Work Monitor | .squad\agents\ralph\charter.md | Active |
| Rai | Responsible AI Reviewer | .squad\agents\rai\charter.md | Active |
| Fact Checker | Evidence Reviewer | .squad\agents\fact-checker\charter.md | Active |

## Casting

- **Universe:** Descriptive
- The confirmed specialist IDs are `architect`, `terraform`, `mcp`, `agent-demo`, and `tester`.
- Registry and casting history are one SDK-managed transaction with a commit marker.
- Casting records are static configuration; runtime identity, memory and decisions use governed state tools.

## Project Context

- **Project:** foundry-memory-via-mcp-demo
- **Created:** 2026-12-12
- **Target:** Monday, December 14, 2026
- **Track:** Bare-bones public endpoints; all Azure resources in West US 3.
- **Authority:** `SQUAD_BOOTSTRAP_BARE_BONES.md`; G0 prerequisite evidence in `docs\VALIDATION.md`.
- **Current boundary:** Team initialization and G0 only. G1-G5 are not implemented or tested.
- **State:** Preserve `stateBackend: orphan`; all mutable Squad state uses `squad_state` or governed memory tools.
- **Safety:** Synthetic administrative cases only; no personal user information or real PHI in tracked files or memory.
