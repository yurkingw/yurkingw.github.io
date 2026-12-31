# DESIGN — yurkingw.github.io

公开 UI 改动以当前 `css/home.css` 与 `index.html` 为准。外观是 Flint 冷石灰（`#9`，2026-12-06）。Day 与 Night 共用同一套石灰中性色，没有独立 `--accent`。

核对基线：`main` @ `ea29282be289bdc0325055879981505c14e154df`。

## 1. 外观与设计系统

字体（均在 `css/home.css` 用 `@font-face` 声明，`font-display: swap`，只提供 `normal` 风格）：

- 字标、`h1`、入口标题：`--font-serif: "Cormorant Garamond", Georgia, serif`。文件为 `fonts/cormorant-garamond-latin-400-normal.woff2`（weight 400）与 `fonts/cormorant-garamond-latin-500-normal.woff2`（weight 500）。
- 正文与控件：`--font-sans: "Plus Jakarta Sans", "Noto Sans SC", "PingFang SC", ui-sans-serif, sans-serif`。文件为 `fonts/plus-jakarta-sans-latin-400-normal.woff2` 与 `fonts/plus-jakarta-sans-latin-500-normal.woff2`。
- 本仓库不附带 CJK 字体文件。许可文本在 `fonts/OFL.txt`。
- `html { font-size: 16px; }`。`body` 为 `font-size: 16px`、`line-height: 24px`、`font-weight: 400`、`font-synthesis: none`。

间距八级：`--s-1: 4px`、`--s-2: 8px`、`--s-3: 12px`、`--s-4: 16px`、`--s-5: 24px`、`--s-6: 32px`、`--s-7: 48px`、`--s-8: 64px`。默认 `--pad-x: var(--s-5)`。`max-width: 390px` 时 `--pad-x: var(--s-4)`。`--inset-card: 44px`；`max-width: 639px` 时改为 `24px`。`--measure-home: 36rem`。

圆角：`--radius-md: 16px`、`--radius-lg: 20px`、`--radius-pill: 999px`。本文件没有 `--radius-sm`。

版心：`main` 与 `.colophon` 使用 `width: min(640px, calc(100% - 2 * var(--pad-x)))`。`.foyer-card` 使用 `width: min(640px, 100%)`，`background: var(--card)`，`border-radius: var(--radius-lg)`，`box-shadow: var(--shadow-card)`。窄屏卡片内边距 `32px var(--inset-card) 28px`；`min-width: 640px` 时为 `48px var(--inset-card) 40px`。

Day（`:root, [data-theme="day"]`）：

| Token | 值 |
| --- | --- |
| `--ground` | `#E8E6E5` |
| `--card` | `#F8F7F6` |
| `--card-hover` | `#F1EFEE` |
| `--ink` | `#242221` |
| `--body` | `#4A4846` |
| `--meta` | `#5C5A58` |
| `--line` | `#D3D1CF` |
| `--pill` | `#D3D1CF` |
| `--pill-hover` | `#C5C3C1` |
| `--cta` | `#242221` |
| `--cta-contrast` | `#F8F7F6` |
| `--shadow-card` | `0 1px 2px rgba(36, 34, 33, 0.04), 0 10px 28px rgba(36, 34, 33, 0.06)` |

Night（`[data-theme="night"]`，以及 Auto 且 `prefers-color-scheme: dark` 时的 `:root:not([data-theme="day"]):not([data-theme="night"])`；CSS 注释要求这两块保持一致）：

| Token | 值 |
| --- | --- |
| `--ground` | `#1E1C1B` |
| `--card` | `#2B2928` |
| `--card-hover` | `#242221` |
| `--ink` | `#E8E6E5` |
| `--body` | `#B8B6B4` |
| `--meta` | `#9C9A98` |
| `--line` | `rgba(232, 230, 229, 0.12)` |
| `--pill` | `#373533` |
| `--pill-hover` | `#444240` |
| `--cta` | `#E8E6E5` |
| `--cta-contrast` | `#1E1C1B` |
| `--shadow-card` | `0 0 0 1px rgba(232, 230, 229, 0.10), 0 16px 40px rgba(0, 0, 0, 0.40)` |

字号角色（以现行 CSS 为准，不再使用已删除的 `--t1`–`--t6` 变量名）：

- 字标 `.wordmark`：衬线 22px / weight 500；`max-width: 390px` 时 20px。
- `h1`：窄屏 28px / weight 500 / `line-height: 1.15`；`min-width: 640px` 时 40px / weight 400 / `line-height: 48px`。颜色必须是 `--ink`，字体必须是 `--font-serif`。
- 导语 `.lede` 与入口说明 `.entry-blurb`：无衬线 16px / 24px，颜色 `--body`。
- 入口标题 `.entry-title`：衬线 24px / 31px / weight 500。悬停与 `:focus-visible` 时仍为 `--ink`。
- 入口箭头 `.entry-hint`：18px，颜色 `--meta`。
- 主题按钮与页脚：13px。页脚颜色 `--meta`。

顶栏 `.top` 背景透明。`.top-inner` 最小高度 `var(--s-8)`（64px），左右内边距 `max(var(--pad-x), 6.5%)`。主题控件是 `.seg.theme-switch` 胶囊：轨道 `var(--pill)`，选中按钮 `var(--cta)` 底、`var(--cta-contrast)` 字。按钮可见高度 `min-height: 32px`，并用 `::before` 把热区拉到 44px。字标同样有 44px 热区。

`favicon.svg` 为 32×32：底 `#242221`，底部一条 `#F8F7F6`。

动效：`prefers-reduced-motion: no-preference` 时 `.foyer-card` 使用 `foyer-rise`（200ms，自 `translateY(6px)` 升起），若干表面做 200ms 颜色过渡。`prefers-reduced-motion: reduce` 时取消卡片动画。

禁止重新引入 `scripts/check-home.sh` 已否定的旧色与写法，包括 `#2f5f9e`、`#b54a4a`、`#EFE6DA`、`#F8F4ED`、`#1A1613`、`#0a0b0c`，以及 `--accent`、`--bg:`、`--surface`、`backdrop-filter`、字体 `Inter`、`background: #000`、`border-radius: 0;`、`grid-template-columns: 1fr 1fr`。

主题写入 `localStorage` 键 `ygh-theme`。`Auto` 对应 `system`，不设置 `data-theme`。`scripts/check-home.sh` 禁止 HTML/CSS 出现 `xgr-theme`。

## 2. 信息架构与页面层级

本仓库只发布根路径上的一张门厅页：

- `/` → 源文件 `index.html`。组装后位于 `_site/index.html`。
- 站内资源：`css/home.css`、`favicon.svg`、`fonts/` 下四份 `woff2` 与 `fonts/OFL.txt`。
- 子站入口（同 origin 的项目站路径，页面本身不在本仓库）：`/x-good-reads/`、`/briefings/`。

没有第二张本仓库 HTML 页，没有标签页、搜索、RSS 或独立语言站点。文档 `lang="en"`。`<meta name="description">` 与导语同为 `Reading, notes, and quiet tools.`。`<meta name="color-scheme" content="light dark">`。

首屏顺序：

1. 顶栏：字标 `Veiled Empyrean`，右侧 `Auto` · `Day` · `Night`（分隔点 `.seg-gap` 在 CSS 里 `display: none`，但仍保留在 HTML 中供 `scripts/check-home.sh` 锁定）。
2. `.foyer-card`：`h1` `Veiled Empyrean`，导语，然后 `.entries`。
3. 每条入口：衬线标题、无衬线说明、右侧 `→`（`aria-hidden="true"`）。`Good Reads` 在上，`Briefings` 在下。
4. 页脚：`Independent pages. Sources stay with their authors.`

断点与可读性：

- `max-width: 639px`：`--inset-card` 收到 24px。
- `min-width: 640px`：`main` 上内边距 56px；卡片上下内边距加大；`h1` 升到 40px / 48px。
- `max-width: 390px`：`--pad-x` 收到 16px；`.top-inner` 换行；字标 20px；主题胶囊保持内容宽度并靠右，避免拉成通栏。
- `html` 与 `body` 使用 `overflow-x: clip`。
- 点击热区：字标与主题按钮按 44px 设计。

## 3. 交互与状态约定

本站是静态 HTML。交互只有 `index.html` 里的两段内联脚本，没有单独的 `.js` 文件。

- 主题：`Auto` / `Day` / `Night`，对应 `data-theme-set` 的 `system` / `day` / `night`。选择写入 `ygh-theme`。`read()` 只接受这三个值，否则回到 `system`。`localStorage` 抛错时脚本吞掉异常，页面继续用当前外观。
- 首屏防闪：`<head>` 脚本只在已保存值为 `day` 或 `night` 时提前设置 `data-theme`。`system` 留给 CSS 媒体查询。
- 无 JavaScript：入口 `<a>` 仍可导航；未写 `data-theme` 时外观跟随 `prefers-color-scheme`。主题按钮留在页面上，但无法改存储。HTML 初始状态是 Auto 的 `aria-pressed="true"`，Day 与 Night 为 `false`。
- 键盘：`a:focus-visible` 与 `button:focus-visible` 使用 `outline: 1px solid var(--ink)`，`outline-offset: 2px`。
- 空态：门厅始终渲染两条入口，没有「暂无内容」文案。`scripts/check-home.sh` 禁止把入口做成禁用或 Coming soon。
- 错误态：本仓库没有客户端请求，也没有错误横幅。子站 404 或改版不由本页修复；本页只保证自己的 `href` 仍指向 `/x-good-reads/` 与 `/briefings/`。
- 减少动效：见第 1 节 `prefers-reduced-motion`。
- 外链：当前 `index.html` 的链接都是同站路径或本站 canonical，没有 `target="_blank"`，也没有第三方脚本 `src`。

## 4. 视觉与功能验收基线

本地静态检查与部署后公网抽检分开记录。仓内只读入口以 `.claude/skills/verify/SKILL.md` 为准。

本地静态检查（不连外网、不启动端口）：

- `bash scripts/check-home.sh` 退出码 0，并打印 `check-home: ok`。
- `index.html`、`css/home.css`、`favicon.svg`、四份 `woff2`、`fonts/OFL.txt` 存在。
- HTML 引用的样式与图标、CSS 引用的字体文件都能在仓库里找到。
- 工作流文本仍包含：PR 上运行 `scripts/check-home.sh` 与 `scripts/assemble-site.sh`；仅 `main` 的 `push` 或 `workflow_dispatch` 部署；上传 `_site` 且 `include-hidden-files: true`。

`bash scripts/assemble-site.sh` 会删除并重写 `_site/`。它属于 CI `check` 作业与发布准备，不属于 verify 技能的只读块。需要核对产物时，在接受 `_site/` 被写出的前提下单独执行，并确认 `_site/index.html`、`_site/css/home.css`、`_site/favicon.svg`、四份 `_site/fonts/*.woff2`、`_site/fonts/OFL.txt`、`_site/.nojekyll` 存在。`README.md` 与 `.github/` 不应出现在 `_site/`。

部署后公网抽检（verify 技能不做）：

- `https://yurkingw.github.io/` 返回门厅 HTML，标题为 `Veiled Empyrean`。
- 两条入口分别打开 `https://yurkingw.github.io/x-good-reads/` 与 `https://yurkingw.github.io/briefings/`。
- Day / Night / Auto 可切换；约 375px 与 390px 宽度下 Night 仍可见可点。
- 不要把本地 `check-home: ok` 说成公网已经更新。README 写明：公开 URL 停留在上一份部署，直到一次 `main` 部署成功。

明确禁止：改回 day-blue / night-red 强调色；引入 `--accent`、`Inter`、`backdrop-filter`；把公开名改回 `yurKing`；把 Briefings 改回 Coming soon；在窄屏裁掉 Auto · Day · Night；用 `overflow: hidden` 掩盖横向溢出（现行写法是 `overflow-x: clip`）；把浅色选中药丸重新写成 `#000`。

## 5. 长期设计原则（Durable Design Principles · /design-principles）

### 可机械化约束（Mechanical Constraints / Shift Left）

凡可由现有脚本、工作流或只读 verify 锁死的约束，按下表下沉，不靠临场目测：

| 机械约束 | 锁死入口 |
| --- | --- |
| 公开名、导语、两条 live 入口、页脚、`ygh-theme`、主题按钮与 `.foyer-card`；恰好 2 条 entry；禁止 Coming soon / `yurKing` / `xgr-theme` | `scripts/check-home.sh` |
| Flint Day/Night token、八级间距、640px 版心、44px 热区、衬线标题、减少动效；禁止旧强调色、`--accent`、`Inter`、`backdrop-filter`、`background: #000` | `scripts/check-home.sh` |
| 四份 `woff2` 存在，且 CSS 引用现行拉丁子集文件名 | `scripts/check-home.sh` |
| Night token 在显式 Night 与系统深色两处各出现至少一次 | `scripts/check-home.sh` 的 `count_exact` |
| `h1` 使用 `--font-serif` 与 `--ink`；入口标题悬停保持 `--ink` | `scripts/check-home.sh` 内嵌 `awk` |
| PR 与 `main` 先跑结构检查再组装；仅 `main` 部署；上传包含隐藏文件 | `.github/workflows/pages.yml` |
| 组装复制清单、`.nojekyll`、四份字体进入 `_site/` | `scripts/assemble-site.sh`（CI 执行；verify 只做 `bash -n` 与源文件存在性） |
| 源文件与站内资源引用完整、三件套章节、引用路径、密钥形态（只报文件名）、私密本机路径前缀、工作区范围 | `.claude/skills/verify/SKILL.md` |

### 判断原则（Tradeoff Rules）

只放无法静态检查的长期设计判断。能被上表锁死的条目不再重复。

| 原则 | 取舍方向（优先 X 而非 Y） | 适用边界 / 例外 |
| --- | --- | --- |
| 根站职责 | 优先做门厅分流，把长文留在子站 | 子站路径保持 `/x-good-reads/` 与 `/briefings/`；本仓库不复制那些页面 |
| 公开界面语言 | 优先英文控件与导语 | 中文若出现，依赖系统 CJK 回退字体，不为此新增 webfont |
| 壳层稳定 | 优先沿用 Flint 冷石灰共享 token，避免根站单独调色 | `css/home.css` 注释写明名称与值属于共享壳，不要按站点重染色 |
| 主题默认 | 优先 Auto 跟随系统，并把选择存在 `ygh-theme` | 无脚本时保持 CSS 的系统跟随；不要改存储键 |
| 窄屏完整 | 优先让 Auto · Day · Night 在窄屏仍可见可点 | 现行换行断点是 `max-width: 390px`；`#4` 的动机是约 375px 仍能看到 Night |
| 入口状态 | 优先两条都是可点击的 live 链接 | 子站暂时不可用时先问人，不要自行改回 Coming soon |
| 发布路径 | 优先 GitHub Actions 上传 `_site`，并带上 `.nojekyll` | Pages Source 必须是 GitHub Actions；合并仍是单独的人工步骤 |
| 新需求 | 优先先对照本节与 `docs/PRODUCT.md` 第 3、4 节，再用 `scripts/check-home.sh` 或仓内文件验证 | 冲突时停下请人拍板；可复现缺陷下沉为检查脚本或 verify 块 |
