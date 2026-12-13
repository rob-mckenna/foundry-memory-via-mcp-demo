# foundry-memory-via-mcp-demo
Demonstrates Essential, Intelligent, and Adaptive Memory for Microsoft Foundry Prompt Agents using MCP and Azure Cosmos DB as an alternative to native Memory Store.

## Bare-bones track

Target: **Monday, December 14, 2026**. All customer-created Azure resources must be in **West US 3**.

The confirmed nine-member Squad is initialized. Terraform **actually deployed, then explicitly authorized teardown removed** the dedicated West US 3 infrastructure. **Cleanup PASS**: 21 managed resources destroyed, resource group absent, Terraform state empty and model/resource GETs return 404. **Current G0 is FAIL for this environment's required public architecture; G1-G5 remain NOT TESTED** because inherited governance blocked public Cosmos/Storage dependencies before integration. No policy bypass, forbidden networking, MCP package or agent deployment was performed.

- [Scope and acceptance requirements](SQUAD_BOOTSTRAP_BARE_BONES.md)
- [Verified deployment contract and owner blockers](docs/DECISIONS.md)
- [Executed checks and honest gate verdicts](docs/VALIDATION.md)
- [Deployed infrastructure, cost, package handoff and safe cleanup](infra/README.md)

The intended design is new Foundry Basic setup, three ordinary Prompt Agents, one public authenticated Functions MCP server and application Cosmos memory. Foundry platform conversation state is separate. This track does not modify the other track.

### Costs and limitations

**rg-pa-memory-demo-wus3 was removed December 12, 2026; no active demo resources remain.** Historical planning cost was **$39/month** under the small-demo assumptions in [infra/README.md](infra/README.md), not an invoice or free claim. Incurred charges are not reversed by deletion; review the final Azure bill. Foundry's deleted-account record remains until its reported purge at **December 14, 21:57:08 UTC**, and the deleted workspace has a 14-day recovery window; no purge was attempted.

Executed cleanup: `.\scripts\teardown.ps1 -ResourceGroup rg-pa-memory-demo-wus3 -Destroy`. Source, local state/backup, saved plans and historical handoff are preserved. Cleanup evidence is in [docs/VALIDATION.md](docs/VALIDATION.md) and ignored `infra\artifacts\cleanup*.json`. Cleanup execution PASS does **not** mean G5's full playground/reset rehearsal passed.

The scoped Functions custom-handler MCP design uses public-preview hosting. Local header/route/scope proof passed; deployed host-key authentication and Foundry connection delivery still require G1 traces. Current Core Tools 4.17.0 and Foundry SDK 2.12.0 are installed under ignored `.tools\` without changing global PATH or trust settings. Only synthetic administrative fixtures are allowed: no real PHI, payer criteria, clinical decisions, native Memory Store, Search, private networking, Hosted Agents or custom UI. Approval of procedures is a separate trusted administrative operation, never an agent tool.

Any new deployment requires renewed authorization and a governance-approved compliant remedy retaining West US 3 and the public architecture. Architect owns reassessment; the completed teardown did not resolve the G0 policy blocker.
