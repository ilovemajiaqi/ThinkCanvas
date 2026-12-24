[English](README.en.md) | 简体中文

<div align="center">

<img src="assets/screenshots/icon-fox.webp" width="96" alt="ThinkCanvas" />

# ThinkCanvas

**口袋里的可视化 AI 教师** —— 边讲边画，把「只给答案」变成「让你看懂」

[![Release](https://img.shields.io/github/v/release/ilovemajiaqi/ThinkCanvas?style=flat-square&color=C65D1A)](https://github.com/ilovemajiaqi/ThinkCanvas/releases)
[![CI](https://img.shields.io/github/actions/workflow/status/ilovemajiaqi/ThinkCanvas/ci.yml?branch=main&style=flat-square)](https://github.com/ilovemajiaqi/ThinkCanvas/actions/workflows/ci.yml)
[![License](https://img.shields.io/github/license/ilovemajiaqi/ThinkCanvas?style=flat-square)](LICENSE)
[![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?style=flat-square&logo=flutter&logoColor=white)](frontend/pubspec.yaml)
[![FastAPI](https://img.shields.io/badge/FastAPI-0.110+-009688?style=flat-square&logo=fastapi&logoColor=white)](backend/requirements.txt)

[在线介绍](https://060709.xyz/thinkcanvas) · [产品 PRD](docs/PRD.md) · [Agent 设计](docs/agent-capability.md) · [验收清单](V2_ACCEPTANCE_TEST.md)

</div>

---

## 这是什么

ThinkCanvas 是一个本地优先的 AI 数学教师。和「问一句答一句」的聊天框不同，它在讲解的同时把
**函数图像、流程图、结构化笔记**直接画在你的白板上；V2.0 再补上学生档案、错题本和知识库，
让 AI 从「失忆的答疑工具」变成**认识学生的 AI 教师**。

> 讲解 → 白板动作 → 沉淀笔记 → 记进档案 → 复习错题，一条学习闭环。

## ✨ 核心特性

- **边讲边画**：AI 回答流式输出的同时，白板实时生成函数图 / 流程图 / 笔记
- **格式即工具**：不走 function-calling —— 模型按约定输出 `ggbscript` / `mermaid` / `note`
  代码块，客户端解析器 `BlockParser` 实时解析成白板动作，对任意 OpenAI 兼容模型通用
- **学习闭环（V2.0）**：学生档案 · 错题本 · 知识库 · 学习进度
- **本地优先**：对话、笔记、档案存在本机 SQLite；模型走你自己的 API Key（BYOK）
- **容错解析**：流式分块可能把格式切断 → 缓冲级标准化 + 后处理重试 + 失败降级

## 📸 界面

<table>
<tr>
<td align="center"><img src="assets/screenshots/shot-home.webp" width="210" alt="首页" /><br/><sub>首页 · 对话学习入口</sub></td>
<td align="center"><img src="assets/screenshots/shot-board-parabola.webp" width="210" alt="白板 · 二次函数图像" /><br/><sub>白板 · 二次函数图像</sub></td>
<td align="center"><img src="assets/screenshots/shot-board-flowchart.webp" width="210" alt="白板 · Mermaid 流程图" /><br/><sub>白板 · Mermaid 流程图</sub></td>
<td align="center"><img src="assets/screenshots/shot-note-summary.webp" width="210" alt="笔记 · 要点提炼" /><br/><sub>笔记 · 要点提炼</sub></td>
</tr>
<tr>
<td align="center"><img src="assets/screenshots/shot-note-login.webp" width="210" alt="笔记 · 结构化总结" /><br/><sub>笔记 · 结构化总结</sub></td>
<td align="center"><img src="assets/screenshots/shot-profile.webp" width="210" alt="学习档案" /><br/><sub>学习档案 · 知识点掌握度</sub></td>
<td align="center"><img src="assets/screenshots/shot-wrongbook.webp" width="210" alt="错题本" /><br/><sub>错题本 · 收藏与复习</sub></td>
<td align="center"><img src="assets/screenshots/shot-settings.webp" width="210" alt="设置 · BYOK" /><br/><sub>设置 · 本机模式 + BYOK</sub></td>
</tr>
</table>

## 🎬 宣传片

[![ThinkCanvas 宣传片 · 40 秒](assets/screenshots/promo-poster.webp)](https://060709.xyz/assets/media/thinkcanvas/promo.mp4)

<sub>40 秒 · 1920×1080 · 点封面直接在线播放。要存下来：[v2.0.0 Release 资源](https://github.com/ilovemajiaqi/ThinkCanvas/releases/tag/v2.0.0) 里也挂了 `thinkcanvas-promo.mp4`（GitHub 的 release 资源是强制下载，所以播放走上面那个链接）。素材许可见 [assets/CREDITS.md](assets/CREDITS.md)。</sub>

## 🏗 架构

```
┌────────────── Flutter App（Android / iOS）──────────────┐
│  UI（聊天 / 白板 WebView / 笔记 / 档案）                  │
│  Harness（客户端 Agent）：LLM 客户端 → 流式解析 → 白板动作   │
│  SQLite：会话 · 消息 · 笔记 · 档案 · 错题 · 知识库          │
└───────────────────────────┬──────────────────────────┘
                            │ 可选：自托管 FastAPI
                 ┌──────────▼──────────┐
                 │  chat / resource 路由 │
                 │  Harness · litellm    │
                 └───────────────────────┘
```

| 模块 | 说明 |
| --- | --- |
| `frontend/` | Flutter 客户端：UI、白板 WebView、客户端 Harness、本地 SQLite |
| `backend/` | FastAPI 服务：会话与资源接口（可选，本地直连模型也能跑） |
| `docs/` | 产品 PRD、Agent 能力设计、交互设计、V2 敏捷计划 |
| `frontend/assets/webview/` | 本地白板渲染资源（jsxgraph / mermaid） |

## 🚀 快速开始

**环境**：Flutter 3.x（Dart ≥ 3.11）· Python ≥ 3.11

```bash
# 1. 客户端
cd frontend
flutter pub get
flutter run                      # 需要连接 Android / iOS 设备

# 2. 后端（可选）
cd backend
pip install -r requirements.txt
cp .env.example .env
uvicorn app.main:app --port 8002
```

首次启动后在设置页填入自己的模型 API Key（支持任意 OpenAI 兼容接口）。

配置项见 [`backend/.env.example`](backend/.env.example)：`SQLITE_PATH`、`STORAGE_PATH`、
`DEFAULT_MODEL`、`DEFAULT_PROVIDER`、`PORT`、`CORS_ORIGINS`。

## 📚 文档

| 文档 | 内容 |
| --- | --- |
| [docs/PRD.md](docs/PRD.md) | 产品需求文档 v1.0 |
| [docs/agent-capability.md](docs/agent-capability.md) | Agent 六维能力与「格式即工具」设计 |
| [docs/interaction-design.md](docs/interaction-design.md) | 交互与设计体系 |
| [docs/v2-agile-tasks.md](docs/v2-agile-tasks.md) | V2.0 敏捷开发任务 |
| [V2_ACCEPTANCE_TEST.md](V2_ACCEPTANCE_TEST.md) | 真机验收清单 |
| [TEST_SPEC_FULL.md](TEST_SPEC_FULL.md) | 测试规范全文 |

## ⚠️ 边界与已知问题

- 个人项目，**尚未做外部用户验证**；原型可玩 ≠ 产品验证
- 本地存储、不落服务器；模型调用需要联网
- 白板渲染依赖 WebView（Android WebView / iOS WKWebView）

## 🤝 参与贡献

欢迎 Issue 和 PR，详见 [CONTRIBUTING.md](CONTRIBUTING.md) 和 [行为准则](CODE_OF_CONDUCT.md)。

## 📄 许可

[MIT](LICENSE) © 2026 许老六
