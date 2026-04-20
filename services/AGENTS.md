# services/

Thin, **optional** backends. The game works fully without any of these running.

Three services:

- **sync-api** — encrypted save blob storage across a user's own devices.
- **story-export** — server-side render of Story Studio captures.
- **licensing** — per-seat activation for schools, libraries, therapists.

## STRUCTURE
```
sync-api/       # FastAPI. Stores opaque encrypted blobs keyed by an anonymous install token.
story-export/   # FastAPI. Receives gameplay recording, outputs MP4 + PDF storybook.
licensing/      # FastAPI + SQLModel. Institutional per-seat activation portal backend.
```

Each service: its own `pyproject.toml`, Dockerfile, `app/`, `tests/`, `alembic/` (if stateful).

## WHERE TO LOOK
| Task | Location |
| --- | --- |
| "Sync isn't working" user report | `sync-api/app/` — first check `/healthz`, then blob GET/PUT path |
| Story export job stuck | `story-export/app/workers/` — jobs are ephemeral; on failure, return to client and re-render locally |
| School license activation | `licensing/app/routes/activation.py` + `apps/schools-portal/` |

## CONVENTIONS
- **Services know nothing about children.** They operate on opaque tokens and encrypted blobs. Zero PII.
- **No service is on the critical path of gameplay.** The client works offline and syncs opportunistically.
- **FastAPI + Pydantic v2, Python 3.12, `uv`, `ruff`, `mypy --strict`.**
- **Every endpoint has an integration test** against a real ephemeral DB (SQLite in tests, Postgres in prod).
- **OpenAPI schema is the contract.** Clients generate from it.

## ANTI-PATTERNS (THIS PROJECT)
- **NEVER** log request bodies. Log metadata only (status, latency, opaque token hash).
- **NEVER** accept a child's name, email, age, device ID, or any identifier that isn't the anonymous install token.
- **NEVER** introduce a "recommended" or "personalization" endpoint. Services do not profile users.
- **NEVER** add an endpoint that the game client requires for first-run or scene-load. That path is sacred.
- **NEVER** couple services. `sync-api` going down must not affect `story-export` or `licensing`.

## UNIQUE STYLES
- **Encryption keys are derived per-install, never stored server-side.** Server cannot decrypt a save. If a save is lost, it is lost — we accept this in exchange for genuine privacy.
- **Retention**: `sync-api` blobs auto-delete 13 months after last touch. `story-export` jobs auto-delete 24h after delivery. Configured, not optional.

## COMMANDS
```bash
task services:dev:all        # run all three locally on 7001-7003
task dev:services            # alias of the above
```

## NOTES
- **Deployment target**: small k8s cluster under `infra/k8s/`. Self-hostable by institutional customers (schools can run their own `licensing` + `sync-api`).
- **Regional hosting**: EU + US production. No data ever leaves the user's region.
