# 02 — Dependency Topology

**Investigation date:** 2026-12-12
**Primary evidence:** `agent-workflow/pyproject.toml` (`068ca99`),
`agent-workflow-benchmark/pyproject.toml` (`c9a3f55`), `Jenkinsfile`,
`scripts/install-release-dependencies.sh`, repository READMEs, and installed
skill sources.

## Verified runtime dependencies

`agent-workflow` 0.13.0 declares exactly two mandatory runtime dependencies:

```toml
dependencies = ["jsonschema>=4.18,<5", "PyYAML>=6.0.3,<7"]
```

Everything else is optional:

| Extra | Pin | Purpose | Runtime necessity |
|---|---|---|---|
| `dev` | pytest, build, setuptools | Development | No |
| `eval` | `inspect-ai==0.3.268`, `inspect-swe==0.2.71` | External evaluation harness | Optional |
| `stats` | `scipy>=1.11,<2` | Statistics | Optional |
| `typesafe` | `typesafe-sdk==0.6.0` | TypeSafe/Jev semantic provider | Optional |
| `comparative-eval` | `agent-workflow-comparative-eval>=0.3.1,<0.3.5` | Comparison records/statistics | Optional |
| `completion` | `shtab>=1.7,<2` | Shell completion | Optional |
| `mcp` | `mcp==1.28.1` | MCP server | Optional |

The core package can be installed and used without any sibling repository.

## Cross-repository edges

| From | To | Kind | Evidence |
|---|---|---|---|
| agent-workflow-benchmark | agent-workflow | Hard Python dependency `>=0.13,<0.14` | benchmark `pyproject.toml` |
| agent-workflow-benchmark | agent-workflow-comparative-eval | Hard pin `==0.3.4` | benchmark `pyproject.toml` |
| agent-workflow-benchmark | typesafe-sdk | Optional `semantic-review` / `agentic-jev` extras | benchmark `pyproject.toml` |
| agent-workflow-benchmark | inspect-ai / inspect-swe | Optional `inspect` / `agentic-jev` extras | benchmark `pyproject.toml` |
| agent-workflow Jenkins CI | agent-workflow-benchmark | Pinned Git commit `a4b0b3e0…` in a compatibility stage | `Jenkinsfile:68` |
| agent-workflow release install | agent-workflow-comparative-eval | Git revision read from a lock field | `scripts/install-release-dependencies.sh:32,47` |
| agent-workflow | OpenSpec CLI 1.13.2 | External executable at import time | `docs/OPENSPEC_INTEGRATION.md` |
| jev-decision-support skill | typesafe-sdk | Isolated `.venv` prepared by its installer | JEV `install.sh` / `SKILL.md` |
| subq-snap skill | `api.subq.ai` | HTTPS service; standard-library client | `subq-snap/scripts/subq_snap.py` |

## Dependency graph

```mermaid
flowchart LR
  AW[agent-workflow 0.13.0]
  BENCH[agent-workflow-benchmark 0.6.9]
  RES[agent-workflow-benchmark-results]
  CE[agent-workflow-comparative-eval 0.3.4]
  TS[typesafe-sdk 0.6.0]
  INSP[inspect-ai / inspect-swe]
  JS[jsonschema]
  YAML[PyYAML]
  OS[OpenSpec CLI 1.13.2]
  JEV[jev-decision-support skill]
  SNAP[subq-snap skill]
  TSSKILL[typesafe-ai-implementation-skill]
  SPECGEN[specgen-aw]
  CONTRACTS[agent-workflow-spec-contracts]
  TSPLUGIN[agent-workflow-typesafe-ai]
  CBM[codebase-memory-cli]
  HERDR[herdr]

  AW --> JS
  AW --> YAML
  AW -. optional .-> CE
  AW -. optional .-> TS
  AW -. optional .-> INSP
  AW -. import boundary .-> OS
  BENCH --> AW
  BENCH --> CE
  BENCH -. optional .-> TS
  BENCH -. optional .-> INSP
  RES -. publishes evidence for .-> BENCH
  JEV -. advises .-> AW
  SNAP -. advises .-> AW
  TSSKILL -. advises .-> AW
  AW -. historical .-> SPECGEN
  AW -. historical .-> CONTRACTS
  AW -. retired plugin .-> TSPLUGIN
  AW -. operator tool .-> CBM
  AW -. optional host .-> HERDR
```

Solid arrows are install-time or execution-time requirements. Dotted arrows are
optional, historical, or advisory.

## Repository classification versus actual dependency

| Repository | Appears in AW manifests? | Actual relationship |
|---|---|---|
| agent-workflow-comparative-eval | Optional extra; release installer | **Real optional dependency** |
| agent-workflow-benchmark | CI compatibility stage only | **Test/benchmark dependency**, not runtime |
| agent-workflow-benchmark-results | No | Evidence archive |
| specgen-aw | No | **Historical**; SpecGen contract retired in 0.13.0 (`docs/OPENSPEC_INTEGRATION.md`) |
| agent-workflow-spec-contracts | No | **Historical** frozen `native-job/v1` contract |
| agent-workflow-typesafe-ai | No | **Retired plugin**; capability integrated as optional extra (`docs/TYPESAFE_PLUGIN_RETIREMENT.md`) |
| jev-decision-support | No | **Skill**, not a Python dependency; uses its own venv |
| subq.ai (SNAP) | No | **Skill**, external HTTP service |
| typesafe-ai-implementation-skill | No | Skill/playbook |
| codebase-memory-cli | No (explicitly optional) | Operator tool; must not be a package prerequisite (`docs/references/WORKTREE_PREFLIGHT.md`) |
| herdr | No | Independent terminal multiplexer/optional host |
| agent-workflow-lab-notebook | No | Historical record |

## Findings

- **Verified:** the runtime dependency surface is small and healthy. There is
  no dependency on any sibling repository for core operation.
- **Verified:** the benchmark repo is the only sibling with a hard dependency
  on Agent-Workflow, and the direction is benchmark -> core, not core ->
  benchmark.
- **Conflict:** the Jenkins benchmark compatibility stage pins
  `a4b0b3e0…` described as validated against Agent-Workflow 0.11.x, while the
  benchmark checkout at `c9a3f55` is 0.6.9 and requires Agent-Workflow
  `>=0.13,<0.14`. CI is therefore validating an older benchmark revision than
  the local source.
- **Inference:** `specgen-aw` and `agent-workflow-spec-contracts` are no longer
  on the runtime path. They remain useful as historical specification
  infrastructure only.
- **Open question:** whether the benchmark plugin should remain a CI concern of
  the core repository at all, or move fully into the benchmark repository's
  pipeline.
