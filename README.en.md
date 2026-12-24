<div align="center">

<img src="assets/screenshots/icon-fox.webp" width="96" alt="ThinkCanvas" />

# ThinkCanvas

**A visual AI tutor in your pocket** — draws while explaining, turning "answers only" into "you actually understand"

[![Release](https://img.shields.io/github/v/release/ilovemajiaqi/ThinkCanvas?style=flat-square&color=C65D1A)](https://github.com/ilovemajiaqi/ThinkCanvas/releases)
[![CI](https://img.shields.io/github/actions/workflow/status/ilovemajiaqi/ThinkCanvas/ci.yml?branch=main&style=flat-square)](https://github.com/ilovemajiaqi/ThinkCanvas/actions/workflows/ci.yml)
[![License](https://img.shields.io/github/license/ilovemajiaqi/ThinkCanvas?style=flat-square)](LICENSE)
[![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?style=flat-square&logo=flutter&logoColor=white)](frontend/pubspec.yaml)
[![FastAPI](https://img.shields.io/badge/FastAPI-0.110+-009688?style=flat-square&logo=fastapi&logoColor=white)](backend/requirements.txt)

[简体中文](README.md) | **English**

[Website](https://060709.xyz/thinkcanvas) · [Product PRD](docs/PRD.md) · [Agent design](docs/agent-capability.md) · [Acceptance checklist](V2_ACCEPTANCE_TEST.md)

</div>

---

## What is it

ThinkCanvas is a local-first AI math tutor. Instead of a text-only chat box, it draws **function graphs, flowcharts and structured notes** on a whiteboard while explaining. V2.0 adds student profiles, a wrong-answer book and a knowledge base, so the AI remembers the student and supports a full learning loop:

> explanation → whiteboard actions → saved notes → profile update → review mistakes.

## Features

- **Explain and draw together**: streamed AI answers produce function plots, flowcharts and notes on the whiteboard in real time.
- **Format is the tool**: no function-calling required — models emit `ggbscript` / `mermaid` / `note` blocks, and the client's `BlockParser` converts them into whiteboard actions.
- **Learning loop (V2.0)**: student profile, wrong-answer book, knowledge base and learning progress.
- **Local-first / BYOK**: sessions, notes and profiles are stored in local SQLite; use your own OpenAI-compatible model API key.
- **Resilient streaming parser**: handles split chunks, retries normalization/handling, and degrades gracefully on failures.

## Screenshots

<table>
<tr>
<td align="center"><img src="assets/screenshots/shot-home.webp" width="210" alt="Home" /><br/><sub>Home · chat entry</sub></td>
<td align="center"><img src="assets/screenshots/shot-board-parabola.webp" width="210" alt="Whiteboard · parabola" /><br/><sub>Whiteboard · quadratic function</sub></td>
<td align="center"><img src="assets/screenshots/shot-board-flowchart.webp" width="210" alt="Whiteboard · flowchart" /><br/><sub>Whiteboard · Mermaid flowchart</sub></td>
<td align="center"><img src="assets/screenshots/shot-note-summary.webp" width="210" alt="Notes · summary" /><br/><sub>Notes · key points</sub></td>
</tr>
<tr>
<td align="center"><img src="assets/screenshots/shot-note-login.webp" width="210" alt="Notes · login flow" /><br/><sub>Notes · structured summary</sub></td>
<td align="center"><img src="assets/screenshots/shot-profile.webp" width="210" alt="Profile" /><br/><sub>Learning profile</sub></td>
<td align="center"><img src="assets/screenshots/shot-wrongbook.webp" width="210" alt="Wrong answers" /><br/><sub>Wrong-answer book</sub></td>
<td align="center"><img src="assets/screenshots/shot-settings.webp" width="210" alt="Settings" /><br/><sub>Settings · local + BYOK</sub></td>
</tr>
</table>

## Architecture

```
Flutter App (Android / iOS)
  UI (chat / whiteboard WebView / notes / profile)
  Harness (client agent): LLM client → streaming parser → whiteboard actions
  SQLite: sessions · messages · notes · profile · wrong answers · knowledge base
        │ optional self-hosted FastAPI
        ▼
  chat / resource routes
  Harness · litellm
```

| Module | Description |
| --- | --- |
| `frontend/` | Flutter client: UI, whiteboard WebView, client Harness and local SQLite |
| `backend/` | Optional FastAPI service for chat/resource endpoints; local direct model calls also work |
| `docs/` | Product PRD, agent design, interaction design and V2 agile plan |
| `frontend/assets/webview/` | Local whiteboard rendering assets (jsxgraph / mermaid) |

## Quick Start

Requirements: Flutter 3.x (Dart ≥ 3.11) and Python ≥ 3.11.

```bash
# 1. Client
cd frontend
flutter pub get
flutter run

# 2. Backend (optional)
cd backend
pip install -r requirements.txt
cp .env.example .env
uvicorn app.main:app --port 8002
```

On first launch, enter your own model API key in Settings (any OpenAI-compatible endpoint works).

Backend configuration is documented in [`backend/.env.example`](backend/.env.example): `SQLITE_PATH`, `STORAGE_PATH`, `DEFAULT_MODEL`, `DEFAULT_PROVIDER`, `PORT`, `CORS_ORIGINS`.

## Documentation

| Document | Contents |
| --- | --- |
| [docs/PRD.md](docs/PRD.md) | Product requirements v1.0 |
| [docs/agent-capability.md](docs/agent-capability.md) | Agent capabilities and "format is the tool" design |
| [docs/interaction-design.md](docs/interaction-design.md) | Interaction and visual design |
| [docs/v2-agile-tasks.md](docs/v2-agile-tasks.md) | V2.0 agile tasks |
| [V2_ACCEPTANCE_TEST.md](V2_ACCEPTANCE_TEST.md) | On-device acceptance checklist |
| [TEST_SPEC_FULL.md](TEST_SPEC_FULL.md) | Full test specification |

## Known Boundaries

- Personal project, not yet validated with external users; playable prototype ≠ product-market fit.
- Local storage, no server-side data upload; model calls need network access.
- Whiteboard rendering depends on WebView (Android WebView / iOS WKWebView).

## Contributing

Issues and PRs are welcome. See [CONTRIBUTING.md](CONTRIBUTING.md) and [CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md).

## License

[MIT](LICENSE) © 2026 许老六
