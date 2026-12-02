# PS UXP 插件（ps-uxp）

Photoshop 侧的 UXP 面板：连接宿主内置中继，接收画布发来的命令。

## 已在真机验证（PS 25.0.0.37 / Windows 11）

- `docs`：列出打开的文档、尺寸、图层名。
- `push`（`newDoc`）：base64 PNG → 临时文件 → `batchPlay open` → 新文档。
- `push`（`layer`）：`batchPlay placeEvent`（session token）→ 新智能对象图层 → 自动命名为「图层 N」；不改动既有图层。
- `pull`：不需要裁切/缩图时直接给原文档 `saveAs.png(..., asCopy=true)`；要裁切/缩图才复制文档（CMYK→RGB、16→8 位、缩放）再导出，最后 `closeWithoutSaving`；**原文档不被弄脏**。
- 错误路径：文档不存在时返回中文错误，PS 不弹错误框。

## 安装（当前阶段）

UXP Developer Tool 不是必须的：PS 会自动加载
`%APPDATA%\Adobe\UXP\Plugins\External\<任意名>_PS\` 下的插件。

1. 把本目录内容拷到 `%APPDATA%\Adobe\UXP\Plugins\External\psnode_PS\`。
2. 重启 Photoshop。
3. 打开一次面板：菜单「增效工具 → PS 节点」。**UXP 插件的主脚本要等面板第一次打开才执行**，之后会自动连中继（默认 `http://localhost:23310`，中继允许本机 PS 免 token）。

对外分发时再打包成 `.ccx` 并做 Adobe 签名。

## manifest 约束（实测）

- 必须 `manifestVersion: 6`，`host` 是对象：`{ "app": "PS", "minVersion": "23.0.0" }`（v5 + 数组形式会被拒：`Expected the host attribute to be an object`）。
- panel entrypoint 需要带 `icons`。
- `requiredPermissions.network.domains: ["http://localhost/"]` 就够用（端口不写进 domains）；用 `127.0.0.1` 会被权限拒绝。
- **UXP 里的 `<input>` 是原生控件，永远画在 DOM 上面**：任何浮层（绝对定位的菜单/气泡）压到输入框，输入框会从浮层里「穿」出来。模型下拉因此改成跟着内容排版的列表（`.picker-list`），不要改回绝对定位的浮层。
- 中文名/文案要求 manifest 是 UTF-8，用 ASCII 写入会把「PS 节点」变成「PS ???」。

## 中继配对

PS 侧请求不带 `Origin`，中继对 `/api/next`、`POST /api/result` 只要求「无 Origin 且来自本机」，因此 PS 面板不用填 token 就能连。画布侧仍然要 token + Origin 白名单。

设置里的「自动获取中继」：先探已填地址的 `/api/health`，再按 `23310–23319` 顺序扫一遍（桌面版从中继端口起试绑 10 个、网页版 agent 固定 23310，两种都覆盖），第一个回 200 的就填进地址框并重连。token 留空即可，不用从画布那边抄。面板启动时第一次连不上也会自动扫一次并切过去（只扫一次，之后交给 3 秒重试）。

## 现状

- 已完成并实测：连接、长轮询、`docs` / `push` / `pull`、错误回填；设置里「自动获取中继」（23310–23319 扫描，token 留空）。
- 透明底：`imaging.encodeImageData` 只能编 JPEG，所以「发送画布 / 从 PS 取回」在没有背景层的文档上改走 PNG；不裁切/缩图时直接另存副本（不复制文档、不闪），要缩图/裁选区才复制文档。导出后读回 PNG 头验证 color type=6，失败才写日志。面板自己的参考缩略图仍用 JPEG（每 3 秒刷新，不能每次复制文档）。
- 待做：图层选择 UI、多文档切换、`.ccx` 打包与签名。
