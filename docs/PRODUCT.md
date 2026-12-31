# PRODUCT — yurkingw.github.io

本文是人类与 agent 共用的产品事实来源。路径、脚本、URL、字段名与仓库现状一致；改产品边界前先改本文。视觉见 [DESIGN.md](DESIGN.md)，安全边界见 [THREAT-MODEL.md](THREAT-MODEL.md)，仓内只读自检见 [`.claude/skills/verify/SKILL.md`](../.claude/skills/verify/SKILL.md)。

核对基线：`main` @ `ea29282be289bdc0325055879981505c14e154df`（2026-12-06，`Include .nojekyll in the root Pages artifact and allow dispatch deploys (#10)`）。本次文档只根据仓内文件与 `git log` 编写，未把公网 200 当作仓内检查结果。

## 1. 一句话定位

- **解决什么问题**：给 `https://yurkingw.github.io/` 一个稳定的公开根入口。访客打开根 URL 后看到站点名、一句导语，以及通往两个已上线子站的入口。
- **目标用户**：公开访客；以及维护根站门厅、跑 GitHub Pages 发布的仓库所有者与协助改站的 agent。站点无登录、无账户。
- **核心价值**：根站只做编辑式门厅（editorial foyer）：公开名 `Veiled Empyrean`，导语 `Reading, notes, and quiet tools.`，两条入口分别指向已存在的项目站 `/x-good-reads/` 与 `/briefings/`。本仓库不发布帖子正文或简报正文。页脚写明 `Independent pages. Sources stay with their authors.`

仓库：`yurkingw/yurkingw.github.io`（GitHub **public** 用户站）。当前 `main` 没有 `package.json`，也没有独立 `.js` 文件；主题逻辑写在 `index.html` 的两段内联脚本里。

## 2. 核心主链路（Must-Have）

1. **访客打开根站。** 公开 URL 是 `https://yurkingw.github.io/`。`index.html` 提供 `<title>Veiled Empyrean</title>`、`link rel="canonical"` 指向该 URL、`favicon.svg`、样式表 `css/home.css`。首屏结构：顶栏字标 `Veiled Empyrean`（`href="/"`）、主题分段控件 `Auto` · `Day` · `Night`、主卡片 `.foyer-card` 内的 `h1` 与导语、两条 `.entry`、页脚 `.colophon`。
2. **从门厅进入子站。** `Good Reads` 链到 `/x-good-reads/`，说明 `One X post, one page.`。`Briefings` 链到 `/briefings/`，说明 `Short intelligence notes.`。`scripts/check-home.sh` 要求恰好 2 条 `<a class="entry`，并禁止 `Coming soon`、`is-soon`、`aria-disabled`。子站页面由各自仓库发布，不在本仓库的 `_site/` 产物里。
3. **主题可切换，无脚本时仍可读。** 文档 `lang="en"`。`localStorage` 键为 `ygh-theme`，取值 `day`、`night` 或 `system`。`<head>` 内脚本在样式表绘制前读取已保存的 `day` / `night` 并设置 `data-theme`。页尾脚本同步 `aria-pressed`，点击后写入存储。`system` 或未设置时不写 `data-theme`，由 `css/home.css` 的 `prefers-color-scheme` 跟随系统。无 JavaScript 时，入口链接与正文仍然可用；主题保持 Auto 的 CSS 行为。
4. **结构检查。** 本地与 CI 的既有入口是 `bash scripts/check-home.sh`。它锁定公开文案、两条入口、`ygh-theme`、四份拉丁子集 `woff2`、Flint 冷石灰 token，并禁止旧强调色与若干退役写法。本仓库没有 `npm test`。
5. **组装发布产物。** `bash scripts/assemble-site.sh` 把 `index.html`、`css/home.css`、`favicon.svg`、`fonts/*.woff2`、`fonts/OFL.txt` 复制到 `_site/`，并写入 `_site/.nojekyll`。`README.md` 与 `.github/` 不进入 Pages 产物。`_site/` 已被 `.gitignore` 忽略。
6. **GitHub Pages 发布。** `.github/workflows/pages.yml`：`pull_request` 只跑 `check` 作业（`scripts/check-home.sh` 然后 `scripts/assemble-site.sh`），不部署。`push` 到 `main`，或 `main` 上的 `workflow_dispatch`，在 `check` 通过后由 `deploy` 作业上传 `_site`（`actions/upload-pages-artifact@v5`，`include-hidden-files: true`）并用 `actions/deploy-pages@v5` 发布。README 要求 Pages **Source** 设为 **GitHub Actions**，不要用分支作为 Pages 源。公开 URL 在一次成功的 `main` 部署之前保持上一份产物。

本地预览若需要，只能在仓外用静态文件服务器打开仓库根或 `_site/`；本仓库没有 `npm run dev` 或其它预览脚本。仓内只读自检不启动常驻服务器。

## 3. 项目与子系统可量化目标（/project-goals）

### 项目级指标

- `bash scripts/check-home.sh` 退出码 0，stdout 含 `check-home: ok`。失败时脚本打印 `MISSING` / `FORBIDDEN` / 计数不符，并以退出码 1 结束。
- `index.html` 中 `<a class="entry` 恰好 2 条；入口 `href` 分别为 `/x-good-reads/` 与 `/briefings/`。
- 四份字体文件存在：`fonts/cormorant-garamond-latin-400-normal.woff2`、`fonts/cormorant-garamond-latin-500-normal.woff2`、`fonts/plus-jakarta-sans-latin-400-normal.woff2`、`fonts/plus-jakarta-sans-latin-500-normal.woff2`。当前字节数依次为 22876、23312、11816、12312。
- 打开或更新 PR、或声称门厅改动可用之前，跑完 `.claude/skills/verify/SKILL.md` 中的全部只读 bash 块且退出码为 0。该技能不执行 `scripts/assemble-site.sh`（该脚本会写 `_site/`），也不连外网。
- `.github/workflows/pages.yml` 在 PR 上跑 `bash scripts/check-home.sh` 与 `bash scripts/assemble-site.sh`。`main` 部署成功后，`https://yurkingw.github.io/` 可打开；这一条属于部署后公网抽检，不在 verify 技能内。
- 公开 UI 文案保持英文。`scripts/check-home.sh` 禁止首页出现 `yurKing`、`Get started`、`Learn more`、`OpenAI`、`Saved`、`About`、`xgr-theme`。

### 子系统成功标准与 Eval 门禁

| 子系统 / 模块 | 可量化成功指标 | 自动验证 / Eval 入口 |
| --- | --- | --- |
| `index.html` 门厅结构 | 标题、字标、`h1`、导语、两条入口、页脚、`ygh-theme`、`role="group"`、`aria-label="Color theme"`、`.foyer-card` 均在；恰好 2 条 entry；无 Coming soon / 禁用入口 | `bash scripts/check-home.sh` |
| `css/home.css` Flint 壳层 | Day/Night token、八级间距、`--measure-home: 36rem`、640px 版心、44px 热区、衬线/无衬线栈被锁定；禁止 `--accent`、`Inter`、旧强调色、`backdrop-filter`、`background: #000` | `bash scripts/check-home.sh` |
| `fonts/` | 四份 `woff2` 存在；`css/home.css` 引用 Cormorant Garamond 与 Plus Jakarta Sans 的 400 文件名 | `bash scripts/check-home.sh`；verify 技能中的源文件存在性检查 |
| 站内资源引用 | `index.html` 引用的 `css/home.css`、`favicon.svg` 存在；`css/home.css` 的四个 `url("../fonts/...")` 指向真实 `woff2` | `.claude/skills/verify/SKILL.md` 第 1 节只读块 |
| `scripts/assemble-site.sh` 与 `.github/workflows/pages.yml` | 组装脚本语法可通过 `bash -n`；工作流在 PR 上只 check、在 `main` 上部署；产物包含 `.nojekyll` 且上传时 `include-hidden-files: true` | verify 技能第 1 节（只读核对脚本与工作流文本，不执行组装）；CI 的 `check` 作业实际执行组装 |
| `.claude/skills/verify/SKILL.md` | 三件套与本技能存在；含 `/project-goals`、`/empirical-research`、`/design-principles` 与威胁模型 4 节标题；引用的仓内路径存在；无密钥形态；无私密本机路径前缀 | 按该技能全文执行 |

## 4. 明确不做（Non-Goals / Anti-Goals）

超出下列边界须先问人。

- 不在本仓库发布 Good Reads 帖子或 Briefings 正文。根站只保留两条入口。
- 不做后端、登录、会话、数据库、评论、搜索、RSS 或分析 SDK。站点是 GitHub Pages 上的只读静态页。
- 不把发布迁到其它静态托管，也不改回「用 `main` 分支根目录作为 Pages 源」。
- 不把 Briefings 入口改回 `Coming soon` / `is-soon` / `aria-disabled`。
- 不把公开名改回 `yurKing`。仓库名、域名、路径与 `ygh-theme` 键保持现状。
- 不重新引入 day-blue / night-red 强调色、`--accent`、`Inter`、`backdrop-filter`，也不把浅色 Auto 选中药丸写成 `#000`（`scripts/check-home.sh` 已禁止 `background: #000`）。
- 不在本仓库托管 CJK 字体文件。中文回退到访客系统上的 `Noto Sans SC` 或 `PingFang SC`。
- 不由 agent 擅自合并 PR，或 force-push `main`。
- 不把本仓库做成通用 CMS，或把子站构建链搬进根站。

## 5. 关键产品取舍记录

| 日期 | 决策 | 放弃的方案 | 原因 |
| --- | --- | --- | --- |
| 2026-11-05 | 根站做成编辑式门厅：字标、一句导语、两条入口（`#1`） | 在根 URL 直接展开子站内容 | 用户站根只负责分流；帖子与简报留在各自项目站 |
| 2026-11-05 | 公开名改为 `Veiled Empyrean`（`#2`） | 继续使用 `yurKing` 作为标题、字标与 `h1` | 公开界面与仓库名分离；`scripts/check-home.sh` 禁止 HTML 出现 `yurKing` |
| 2026-11-05 | Briefings 改为可点击入口，链到 `/briefings/`（`#3`） | 保持 Coming soon / 禁用态 | 子站已可访问；检查脚本同步改为要求 live `href="/briefings/"` |
| 2026-11-05 | 窄屏让主题分段保持可见（`#4`） | 在约 375px 宽度裁切 Night | 主题三档都要能点到；现行 CSS 在 `max-width: 390px` 让顶栏换行 |
| 2026-11-06 | 曾对齐 day-blue / night-red 壳层（`#5`） | 继续使用更早的中性灰壳 | 当时与子站强调色对齐；该套颜色已被 `#9` 替换 |
| 2026-11-06 | 放宽门厅内边距并落下字阶（`#6`） | 保持更紧的列边与旧标题尺寸 | 入口行与标题层级需要可读；现行 `h1` 在窄屏 28px、`min-width: 640px` 时 40px |
| 2026-11-09 | 门厅改为浮卡，并调整入口层级（`#7`） | 无阴影的平面大厅 | 根站用一张卡片承载标题与入口 |
| 2026-11-30 | 浅色 Auto 选中药丸曾改为纯黑（`#8`） | 浅色 Auto 继续用当时的强调色 | 该规则针对已被替换的 `--accent` 壳层 |
| 2026-12-06 | 共享壳层改为 Flint 冷石灰，字体改为 Cormorant Garamond 与 Plus Jakarta Sans，并停止发布 Inter 文件（`#9`） | 继续使用 day-blue / night-red 与 Inter | 石灰中性色成为共享壳；选中药丸改走 `--cta` / `--cta-contrast`；`scripts/check-home.sh` 锁定新 token 并禁止旧色与 `#000` |
| 2026-12-06 | 组装产物写入 `.nojekyll`，上传时 `include-hidden-files: true`，并允许 `main` 上的 `workflow_dispatch` 单独部署（`#10`） | 依赖默认上传（会丢掉点文件） | `actions/upload-pages-artifact@v5` 默认不带点文件，`.nojekyll` 到不了 Pages |

`#8` 的纯黑 Auto 药丸没有保留到当前 `css/home.css`。现行选中态是 `background: var(--cta); color: var(--cta-contrast);`。

## 6. 新需求实证调研门禁（/empirical-research）

新需求、范围扩张或「感觉应该改」的提案，在改产品取舍或开实现 PR 之前按下列三步走。文档 PR 若只对齐已有代码事实，仍须先做第 1 步对照边界。

1. **对照边界**：先核对 [DESIGN.md](DESIGN.md) 第 5 节长期设计原则，以及本文档第 3 节子系统目标与第 4 节「明确不做」。与 Flint 冷石灰、两条 live 入口、GitHub Actions 发布、根站不发布子站正文等边界冲突时，停下请人拍板。
2. **实证检验**：用真实仓内数据、`bash scripts/check-home.sh` 输出、`git log`、或最小一次性原型验证假设。需要看组装结果时，在确认可以写出被忽略的 `_site/` 之后再跑 `bash scripts/assemble-site.sh`；只读自检不要跑该脚本。公网 200 与 Pages 部署须单独实测，不得用本地 `check-home: ok` 代替。
3. **沉淀结论**：结论改变产品取舍时补录第 5 节。发现可复现缺陷模式时下沉为 `scripts/check-home.sh` 断言或 `.claude/skills/verify/SKILL.md` 检查，不堆新散文。
