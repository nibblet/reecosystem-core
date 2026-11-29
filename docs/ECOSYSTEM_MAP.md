# forVEX Ecosystem Map

**Status:** Orchestration routing reference
**Owner:** reecosystem-core
**Companion:** [`AGENT_CONVENTIONS.md`](./AGENT_CONVENTIONS.md) (the shared standard) ·
[`SKILL_SYSTEM_CONTRACT.md`](./SKILL_SYSTEM_CONTRACT.md) (the wire/identity contract)

> Use this to **route any cross-repo task**: find the repo that *owns* the surface
> being changed, send the change there first (contract-first, see
> `AGENT_CONVENTIONS.md` §7), then have dependent repos mirror.

---

## 1. Who owns what

| Repo | Role in forVEX | Owns (authoritative) | Consumes / mirrors |
|------|----------------|----------------------|--------------------|
| **reecosystem-core** | Canonical contracts + orchestrator home base | The horizontal contract (`SKILL_SYSTEM_CONTRACT.md`): identity model, source-of-truth registry, canonical enums, write discipline, routing. Multi-app architecture intent (`ARCHITECTURE.MD`). This standard (`AGENT_CONVENTIONS.md`). The iOS design system: the **ForvexCore** Swift package and `DESIGN_SYSTEM.md`. | Nothing — it is the top of the mirror chain. |
| **recontrol** | Admin **control plane** | **The MCP server + tool registry** (`lib/mcp/tools/**`, `outputSchemas.ts`, transport `app/api/[transport]/route.ts`) that other repos call · OAuth bridge · **authoritative** comp + underwriting engines · authoritative runtime *values* (tier rates, thresholds, fee schedules). | Canonical enum/identity *shapes* from reecosystem-core; vendors `@nibblet/rebuild-engine`. |
| **readvise** | Downstream **operating surface** · **reference implementation** | The `readvise.*` schema + its API (pipeline, notes, pulse, tasks, advisor workspace). Pure underwriting **parsers** in `lib/operate/utils/` (shared with mobile). | MCP tools (from recontrol); underwriting analysis (not the authority); mirrors `@nibblet/rebuild-engine` in `rebuild_packages/`; mirrors the rebuild `ai-tools` domains. |
| **rebuild** | Construction / valuation packages | **The pure, portable estimate engine** `@nibblet/rebuild-engine` (`packages/rebuild-engine/`), wire shape versioned by `CONTRACT_VERSION`. The `forvex-build` app (`rebuild3/`) + root `supabase/migrations/`. | Canonical enums/identity from core. Its engine is vendored by recontrol + mirrored by readvise (downstream of its own contract). |
| **redeal-mobile** | Vertical mobile + Claude skills | Vertical skill workflows (`skills/ARCHITECTURE.md`), per-tool wire schemas (`docs/comps_v2_contract.md`), MCP build sequence. | **MCP tool consumer** (from recontrol). No build-agent team yet. |
| **forvex-underwrite** | Operator **underwriting app** (Expo / React Native) | Its UI and local display rules only. Live-knob recompute from the vendored `@nibblet/underwrite-engine`, gated by a parity check against the server. | recontrol `/api/operate/*` HTTP routes (not MCP); vendors the underwrite engine (`npm run sync:engine`); buy box, comps, enums from upstream. |
| **readvise-ios** | Pipeline **iPhone app** (Swift) | Its UI and local display rules only. | The readvise API (`readvise.*` reads and writes); never calls recontrol or MCP; canonical enums mirrored in `Readvise/Domain/Vocabulary.swift`. |

**Mirror chain (top → down):** reecosystem-core → recontrol (MCP + values) /
rebuild (engine) → readvise + redeal-mobile + forvex-underwrite (consumers of
recontrol) → readvise-ios (consumer of readvise).

---

## 2. Agent surface per repo — AUTHORITATIVE ROUTING ROSTER

> This table is the **authoritative roster** for cross-repo dispatch
> (`AGENT_CONVENTIONS.md` §10). Role names are repo-local and duplicated, so the
> orchestrator routes by **repo name + absolute agent path**, never by bare role
> name. Keep this in sync whenever a repo adds/renames/removes an agent.

Tools/model are standardized (`AGENT_CONVENTIONS.md` §2–§3): read-only roles =
`Glob, Grep, Read[, WebFetch]`; writers = `+ Edit, Write, Bash`; all `model: opus`.

| Repo | Agents dir (absolute) | architect | feature-builder | reviewer | ui-engineer | migrator | mcp-engineer | Specialist notes |
|------|----------------------|:--:|:--:|:--:|:--:|:--:|:--:|------|
| **readvise** | `/Volumes/Lexar/readvise/.claude/agents/` | ✅ | ✅ | ✅ | ✅ | ✅ | — | Reference 5-agent set. |
| **recontrol** | `/Volumes/Lexar/recontrol/.claude/agents/` | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | Adds **mcp-engineer** (owns the tool contract). |
| **rebuild** | `/Volumes/Lexar/REbuild3/.claude/agents/` | ✅ | ▲ `domain-engineer` | ✅ | ✅ | ✅ | — | Builder is the sanctioned alias **domain-engineer** (pure engine focus). |
| **reecosystem-core** | `/Volumes/Lexar/reecosystem-core/.claude/` (no `agents/`) | — | — | — | — | — | — | Contracts/orchestration only; no build-agent team today (see §4). |
| **redeal-mobile** | — | — | — | — | — | — | — | No team yet; MCP consumer (see §4). |
| **forvex-underwrite** | `forvex-underwrite/.claude/agents/` | — | ▲ `app-builder` | — | — | — | ▲ `contract-keeper` | Builder is **app-builder** (screens, state); **contract-keeper** owns `src/api/**` and the engine integration. |
| **readvise-ios** | — | — | — | — | — | — | — | No team yet; readvise API consumer. |

Legend: ✅ present · ▲ present under a sanctioned alias · — not present.

**Dispatch example (repo-qualified):** to review a recontrol change, target
`recontrol` + `/Volumes/Lexar/recontrol/.claude/agents/reviewer.md`, and pass
repo-absolute paths for the files under review. Bare `reviewer` is ambiguous across
the three teams and must not be used for cross-repo dispatch.

**Stability heartbeat:** present in readvise, recontrol, rebuild — each tuned to
that repo's env-independent suites (`AGENT_CONVENTIONS.md` §8).

**Upstream reachability (Tier-2 dependency):** the GitHub remote now exists —
`github.com/nibblet/reecosystem-core`. The mirror Tier-2 CI jobs
(`AGENT_CONVENTIONS.md` §7.1) fetch `raw.githubusercontent.com/nibblet/
reecosystem-core/main/contracts/contract-version.json`. They go **green only once
`contracts/contract-version.json` is on `main`** of that remote — the final unblock
step. Tier-1 (vendored) is unaffected and green today.

---

## 3. Routing quick-reference (where does this change start?)

| If the task touches… | Start in… | Owning agent |
|----------------------|-----------|--------------|
| An MCP tool's name / input / output | **recontrol** | mcp-engineer |
| A shared id / enum / source-of-truth number | **reecosystem-core** (contract) → then owner | architect → reviewer |
| The estimate/valuation engine wire shape | **rebuild** (`CONTRACT_VERSION` bump) | domain-engineer |
| Pipeline / notes / pulse / advisor UX | **readvise** | feature-builder / ui-engineer |
| A schema migration | the repo owning that schema | migrator |
| A vertical mobile skill workflow | **redeal-mobile** | (no team — hand to its session) |

---

## 4. Gaps & follow-ups (orchestrator backlog)

- **redeal-mobile** has no build-agent team yet. As an MCP *consumer* it warrants
  at least `architect` + `feature-builder` + `reviewer` (reviewer enforcing the
  cross-repo protocol), plus `ui-engineer` for the mobile surface. Propose when ready.
- **reecosystem-core** itself could host a lightweight `architect` + `reviewer`
  pair for contract edits, since contract changes are the highest-leverage cross-repo
  events. Optional.
- **rebuild builder-name watch:** `domain-engineer` is a sanctioned alias, but it
  must also cover non-pure app glue in `rebuild3/` so there's no coverage gap. If
  app-side feature work grows, consider adding a plain `feature-builder` alongside it.
- **`ai-tools` mirror:** the construction/valuation advisory domains physically live
  in `readvise:rebuild_packages/ai-tools/` with no canonical counterpart dir in
  rebuild today. Track this as drift to reconcile (decide the canonical home).
