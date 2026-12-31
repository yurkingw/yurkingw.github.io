# THREAT-MODEL — yurkingw.github.io

本文只覆盖本仓库的真实边界：单页静态门厅、两份 shell 脚本、GitHub Actions、GitHub Pages 用户站。控制措施必须能在本仓库执行。不要把通用 Web 应用的登录或 WAF 清单套过来。

对照当前 `main`（`ea29282be289bdc0325055879981505c14e154df`）只读核对过：`index.html`、`css/home.css`、`favicon.svg`、`scripts/check-home.sh`、`scripts/assemble-site.sh`、`.github/workflows/pages.yml`、`README.md`。仓内只读自检入口是 `.claude/skills/verify/SKILL.md`。

## 1. 系统边界与资产

部署环境：公开静态用户站。`main` 上的 `.github/workflows/pages.yml` 在 `ubuntu-latest` 执行 `bash scripts/check-home.sh` 与 `bash scripts/assemble-site.sh`，把 `_site` 交给 `actions/upload-pages-artifact@v5`（`path: _site`，`include-hidden-files: true`）与 `actions/deploy-pages@v5`。站点 origin 为 `https://yurkingw.github.io`。本仓库发布根路径 `/`；`/x-good-reads/` 与 `/briefings/` 由其它仓库发布。

敏感资产：

- 仓库写权限，以及能改 `.github/workflows/pages.yml` 的能力。
- Pages 部署权限：工作流顶层 `contents: read`；`deploy` 作业另需 `pages: write` 与 `id-token: write`。
- GitHub 为 Actions 提供的部署身份。页面、文档与脚本不得写入任何 token 值。
- 所有者私人信息：不要把未公开草稿、私人邮箱、本机路径或 token 写进 `index.html`、`css/home.css`、`docs/` 或技能文件。

信任边界：

- 可信输入：已合并的 `index.html`、`css/home.css`、`favicon.svg`、`fonts/`、`scripts/check-home.sh`、`scripts/assemble-site.sh`、`.github/workflows/pages.yml`。
- 不可信输入：访客浏览器、`localStorage` 里的 `ygh-theme` 值、以及子站路径上的第三方内容。主题脚本只接受 `day`、`night`、`system`；其它值回到 `system`。`localStorage` 异常被空 `catch` 吞掉，不把存储内容写进 DOM。
- 本仓库当前没有用户生成内容，也没有从网络抓取后写入 HTML 的流程。

`index.html` 没有 `Content-Security-Policy` meta，也没有第三方脚本。样式、图标与字体都从本 origin 加载。`css/home.css` 通过相对路径引用 `fonts/` 下的 `woff2`。

## 2. 威胁面与必须守住的红线（In-Scope Hard Red Lines）

| 威胁类别 | 典型风险 | 必须执行的控制 |
| --- | --- | --- |
| 凭据、密钥与私人数据进入公开 git / HTML | 把 token、PAT、云密钥、私钥、本机路径写进页面、工作流、文档或 PR | 静态门厅不需要应用密钥。不要把 token 写入仓库。提交前跑 `.claude/skills/verify/SKILL.md` 的密钥扫描；命中时只打印文件名，不打印匹配行原文。发现泄漏则停止发布并轮换凭据。 |
| 公开仓隐私与敏感路径 | 文档或技能写出操作者机器上的绝对路径、内部主机名或密钥值 | 文档只引用仓内相对路径与公开 URL。verify 技能扫描私密本机路径前缀，命中时只报文件名。 |
| XSS 与危险 URL | 把不可信字符串写入 `innerHTML`；`javascript:` 或 `data:text/html` 进入 `href` / `src` | 当前主题脚本只改 `data-theme`、`aria-pressed` 与 `localStorage`，不把存储值插入 HTML。新增脚本时保持这一写法。页面属性 URL 不得使用 `javascript:`。 |
| 危险外链与新窗口 | 以后若增加 `target="_blank"` 的外链，新页面可拿到 `window.opener` | 当前门厅没有 `target="_blank"`。新增此类链接时必须带 `rel="noopener noreferrer"`。子站入口保持同站路径 `/x-good-reads/` 与 `/briefings/`。 |
| CSP | 以后若引入第三方脚本或远程字体，缺少来源限制 | 当前无第三方脚本，字体自托管。若新增外部脚本或远程字体，须同时给出可执行的 CSP 或等效限制，并更新本文第 4 节白名单。 |
| 供应链、CI 与不可逆操作 | 扩大 Actions 权限；让 PR 工作流直接部署；未批准合并；force-push `main` | 顶层保持 `contents: read`。`deploy` 仅在 `main` 的 `push` 或 `workflow_dispatch` 运行，并使用 `pages: write` 与 `id-token: write`。PR 只跑 `check`。agent 不得擅自合并 PR。改工作流必须单独说明权限变化。`.claude/skills/verify/SKILL.md` 不授权合并 PR，也不授权改站点代码。 |

硬红线（执行时零例外）：

- 不把密钥值写入仓库、HTML、verify 日志或 PR 描述。
- 不在 verify 过程中连外网、不启动常驻服务器或端口、不改线上配置、不打印任何密钥值。
- 不由 agent 合并本仓库的 PR。
- 不把 `scripts/assemble-site.sh` 的写盘行为塞进只读 verify。

## 3. 明确可接受的风险 / 非目标（Accepted Risks & Out-of-Scope）

- 本站是无登录、无会话、无账户资料的公开只读门厅。不需要认证网关、RBAC、CSRF token 或会话固定防护。
- 公开页不要求 WAF、机器人挑战或速率限制。GitHub Pages 承担静态托管。
- 本仓库没有后端数据库，也没有用户登录态。不要为了「更安全」给门厅加登录墙。
- `/x-good-reads/` 与 `/briefings/` 的可用性、内容与安全模型由对应仓库负责。根站只保留入口 `href`。子站 404 或改版不自动构成本仓库缺陷。
- 当前没有 CSP。在继续自托管字体与脚本、且不引入第三方脚本的前提下，这是已接受的现状；一旦引入外部脚本来源，本条不再适用。
- 主题偏好存在访客浏览器的 `localStorage`（键 `ygh-theme`）。这不是账户数据，也不在服务器保存。
- `index.html` 使用内联脚本设置主题。在没有第三方脚本、且脚本不拼接不可信 HTML 的前提下，这是现行实现。
- 公开 git 历史里已有的站点提交（包括已废弃的强调色方案）属于仓库历史，不因此把整站改成安全产品。
- 依赖审计或 GitHub 平台告警本身不自动等于本静态站已被利用。不要在只改 `docs/` 与 `.claude/skills/` 的 PR 里顺手改工作流权限或站点代码。
- 使用公开门厅文案做文档对齐 PR，是日常工作。在 `scripts/check-home.sh` 与 verify 只读块通过之后，按普通文档审阅即可。

## 4. 密钥、外发白名单与安全自检

密钥与环境变量名（只列名称，不列任何值）：

- 本地 `bash scripts/check-home.sh` 与只读 verify 不需要应用密钥。本仓库没有 `.env` 约定，也没有在脚本或工作流里声明自定义密钥名。
- `pages.yml` 使用 GitHub 提供的部署身份。工作流文件本身不出现自定义 secret 名称。`deploy` 作业权限为 `contents: read`、`pages: write`、`id-token: write`。
- 若以后增加密钥，只允许通过环境变量或 GitHub Actions secret 注入，并且本文只补变量名。

允许的外发与来源（按现有代码）：

- 本站页面与资源：`https://yurkingw.github.io/`、`https://yurkingw.github.io/css/home.css`、`https://yurkingw.github.io/favicon.svg`、`https://yurkingw.github.io/fonts/`。
- 同 origin 子站入口：`https://yurkingw.github.io/x-good-reads/`、`https://yurkingw.github.io/briefings/`。
- `index.html` 的 canonical：`https://yurkingw.github.io/`。
- 字体与图标均来自本仓库文件，页面不请求第三方字体或脚本主机。
- `fonts/OFL.txt` 含许可证说明里的公开文档链接；该文本由组装脚本复制进 `_site/fonts/`，但 `index.html` 并不加载它。
- GitHub Actions 在发布时访问 GitHub 自己的 checkout / Pages 部署端点。这是工作流运行环境，不是门厅页面的浏览器外发。

安全与卫生自检以 `.claude/skills/verify/SKILL.md` 为准，至少包括：

- `bash scripts/check-home.sh`
- 源文件与站内资源引用的只读检查
- 三件套结构、引用路径与私密本机路径前缀检查
- 密钥形态扫描：`git grep --untracked -l -I -E`，fail-closed，命中时只输出文件名，不打印匹配行原文
- `git status --short` 与 `git diff --stat main`

全部相关退出码须为 0。verify 过程只读：不连外网、不启动常驻服务器、不改线上配置、不打印密钥值、不改 `index.html` / `css/home.css` / 脚本 / 工作流、不合并 PR。
