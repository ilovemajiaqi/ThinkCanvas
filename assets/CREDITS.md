# 素材与第三方资源

## 界面截图

`assets/screenshots/shot-*.webp` —— ThinkCanvas v2.0 真机实拍（Android，原图 863×1920）：

| 文件 | 画面 |
| --- | --- |
| `shot-home.webp` | 首页 · 对话学习入口（拍照提问 / 错题本 / 知识库 / 学习档案） |
| `shot-board-parabola.webp` | 白板 · 二次函数图像（JSXGraph 实时渲染） |
| `shot-board-flowchart.webp` | 白板 · Mermaid 流程图 |
| `shot-note-login.webp` | 笔记页 · 结构化要点 |
| `shot-note-summary.webp` | 笔记页 · 二次函数要点提炼 |
| `shot-profile.webp` | 学习档案 · 知识点地图与掌握度分层 |
| `shot-wrongbook.webp` | 错题本 · 星标收藏与复习 |
| `shot-settings.webp` | 设置页 · 本机模式 + BYOK 模型配置 |

`assets/screenshots/icon-fox.webp` —— 项目图标（小狐狸）。
`assets/screenshots/promo-poster.webp` —— 宣传片封面（1600×900）。

## 宣传片

`thinkcanvas-promo.mp4` —— 40 秒，1920×1080 / 30fps / H.264 + AAC。
在线播放：<https://060709.xyz/assets/media/thinkcanvas/promo.mp4>（`video/mp4`，浏览器内联播放）；
下载版挂在 [v2.0.0 Release](https://github.com/ilovemajiaqi/ThinkCanvas/releases/tag/v2.0.0) 的资源附件里（GitHub 对 release 资源强制 `Content-Disposition: attachment`，所以播放走上面那个链接），不进 git 历史。

- **BGM**：*Cat Walk* by Arulo —— Mixkit Stock Music Free License（免署名、可商用）
  · 来源 <https://assets.mixkit.co/music/371/371.mp3> · 条款 <https://mixkit.co/license/#musicFree>
- **音效**：Freesound.org，全部 CC0-1.0（无需署名，此处仍列来源）
  - 转场 —— [CJDeets #449645](https://freesound.org/people/CJDeets/sounds/449645/)、[florianreichelt #683101](https://freesound.org/people/florianreichelt/sounds/683101/)
  - 气泡/弹出 —— [chaferwitt #776443](https://freesound.org/people/chaferwitt/sounds/776443/)、[wubitog #188381](https://freesound.org/people/wubitog/sounds/188381/)
  - 翻页 —— [Beussa #749880](https://freesound.org/people/Beussa/sounds/749880/)、[AardsReal #842183](https://freesound.org/people/AardsReal/sounds/842183/)
  - 落点/铺垫 —— [SignatureSoundsOrg #868788](https://freesound.org/people/SignatureSoundsOrg/sounds/868788/)、[apinasaundi #405705](https://freesound.org/people/apinasaundi/sounds/405705/)、[BeaconStudio #859482](https://freesound.org/people/BeaconStudio/sounds/859482/)、[bassimat #858810](https://freesound.org/people/bassimat/sounds/858810/)
  - 键盘 —— [Breviceps #447909](https://freesound.org/people/Breviceps/sounds/447909/)

## 前端内嵌的第三方库

| 资源 | 版本 | 许可 |
| --- | --- | --- |
| `frontend/assets/webview/jsxgraphcore.js`、`jsxgraph.css` | JSXGraph 1.13.1 | 双许可 LGPL / MIT（© 2008-2026 JSXGraph 作者团队） |
| `frontend/assets/webview/mermaid.min.js` | Mermaid 11.16.0 | MIT |

两者随 App 打包在 `frontend/assets/webview/` 下本地加载，不依赖 CDN。
