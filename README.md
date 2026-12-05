# performance-compose-skills

Performance-first AI agent skills for **Jetpack Compose** and **Compose Multiplatform**. Each skill leads with the 3-phase model (Composition → Layout → Drawing) and includes decision trees, critical patterns, and a shared performance toolchain.

Use **[compose-audit](skills/compose-audit/SKILL.md)** to scan an existing codebase for bad practices, classify findings (`critical` / `warning` / `suggestion`), and route each issue to the right fix skill.

**Author:** Santiago Mattiauda  
**License:** Apache-2.0

<img width="1376" height="768" alt="performance-compose-skills" src="https://github.com/user-attachments/assets/5266c4a9-9435-4242-9d4a-9fe0848910af" />

## Skills

| Tier | Skill | Focus | CMP |
|------|-------|--------|-----|
| 1 | [compose-composition-core](skills/compose-composition-core/SKILL.md) | State, recomposition, stability, identity | ✅ |
| 1 | [compose-modifier-system](skills/compose-modifier-system/SKILL.md) | Modifiers, layout/draw phase, `ModifierNodeElement` | ✅ |
| 2 | [compose-effects](skills/compose-effects/SKILL.md) | Side effects, `snapshotFlow`, effect keys | ⚠️ |
| 2 | [compose-animations](skills/compose-animations/SKILL.md) | Animations in Drawing phase, `graphicsLayer` | ✅ |
| 3 | [compose-architecture](skills/compose-architecture/SKILL.md) | Clean Architecture, MVVM, UiState | ⚠️ |
| 3 | [compose-navigation-nav3](skills/compose-navigation-nav3/SKILL.md) | Navigation 3, NavKey, decorators; CMP Nav3 alpha | ⚠️ |
| 4 | [compose-previews-tooling](skills/compose-previews-tooling/SKILL.md) | Previews, Baseline Profiles, profiling | ⚠️ |
| 4 | [compose-quality](skills/compose-quality/SKILL.md) | Accessibility, semantics, UI testing | ⚠️ |
| Audit | [compose-audit](skills/compose-audit/SKILL.md) | Audit Compose/CMP projects; route findings to canonical skills | ✅ |

**CMP column**: ✅ fully commonMain-safe · ⚠️ partial (version-gated or some Android-only items) · ❌ Android-only.

Full registry: [AGENTS.md](AGENTS.md)

## Compose Multiplatform

Every skill in this repo carries a `## CMP Applicability` table documenting which APIs are `commonMain`-safe, which are Android-only, and which require version gates.

**Canonical CMP rules**: [`skills/_shared/cmp-platform.md`](skills/_shared/cmp-platform.md) — source-set map, forbidden imports, `expect`/`actual` patterns, lifecycle version gates (2.8 / 2.10), navigation options (CMP Nav3 alpha), iOS accessibility, tooling matrix, and version pinning.

Quick facts (May 2026):
- `collectAsStateWithLifecycle` in `commonMain`: requires `lifecycle-runtime-compose` ≥ 2.8
- `viewModel { MyViewModel() }` in `commonMain`: requires `lifecycle-viewmodel-compose` 2.10.0 (`org.jetbrains.androidx.lifecycle`)
- CMP Nav3: `org.jetbrains.androidx.navigation3:navigation3-ui` 1.0.0-alpha05 (CMP 1.10+)
- iOS accessibility: semantics → VoiceOver automatically; configure `AccessibilitySyncOptions` on `ComposeUIViewController`
- CMP UI tests: `runComposeUiTest` from `org.jetbrains.compose.ui:ui-test` in `commonTest`

## Installation

Supported agents: **Claude Code**, **Cursor**, **Gemini CLI**, **Antigravity**, **OpenCode**, and **Codex**.

### Quick install (all agents)

```bash
npx skills add santimattius/performance-compose-skills \
  --skill '*' \
  -a claude-code -a cursor -a gemini-cli -a antigravity -a opencode -a codex \
  -y
```

Or from a local clone:

```bash
./scripts/install-skills.sh --local
```

Full paths, native commands, and troubleshooting: **[docs/INSTALL.md](docs/INSTALL.md)**

### Claude Code (marketplace)

```bash
/plugin marketplace add santimattius/performance-compose-skills
/plugin install performance-compose-skills@performance-compose-skills
```

### Gemini CLI (extension)

```bash
gemini extensions install https://github.com/santimattius/performance-compose-skills
gemini extensions update performance-compose-skills
```

### Codex (plugin marketplace)

```bash
codex plugin marketplace add santimattius/performance-compose-skills
```

Then install/enable the plugin from the Plugins directory (`/plugins` in Codex), or per repo in `.codex/config.toml`:

```toml
[plugins."performance-compose-skills@performance-compose-skills"]
enabled = true
```

Manage the marketplace with `codex plugin marketplace list|upgrade|remove`.

### Project registry

Add [AGENTS.md](AGENTS.md) to your Android repo (or symlink it) so agents load the skill index and the Composition → Layout → Drawing rule before writing Compose code.

Each skill is self-contained: `SKILL.md` + `references/` (no external doc dependencies). `compose-audit` also ships `assets/` (report template and routing table).

### Audit only

```bash
npx skills add santimattius/performance-compose-skills \
  --skill compose-audit \
  -a cursor -y
```

Triggers: *"audit my Compose project"*, *"review CMP code"*, *"find perf issues in Compose"*.

## Structure

```
skills/                    # Agent Skills (SKILL.md per skill)
├── _shared/               # Shared cross-skill references
│   ├── README.md          # Index of shared files
│   └── cmp-platform.md   # Canonical CMP platform rules
├── compose-composition-core/
│   ├── SKILL.md
│   └── references/
├── compose-audit/
│   ├── SKILL.md
│   ├── assets/            # AUDIT-REPORT template, routing-table
│   └── references/
├── ...
.claude-plugin/           # Claude Code plugin + marketplace
├── plugin.json
└── marketplace.json
docs/INSTALL.md            # Multi-agent install guide
scripts/install-skills.sh  # Install into all supported agents
AGENTS.md                  # Skill registry (4 tiers + Audit & Triage)
```

## Contributing

Skills follow the [Agent Skills](https://agentskills.io) convention. Pull requests welcome for corrections and Compose API updates — include validation date in the skill's Validation footer.
