---
name: verify
description: 在 yurkingw/yurkingw.github.io 仓库内执行只读自检：门厅结构脚本、源文件与站内引用、三件套文档、密钥形态与工作区范围。在声称改动可用、准备开 PR、或改了 docs/ 与本技能之后使用。
---

# verify — yurkingw.github.io 仓内只读自检

在仓库根目录执行。本仓库没有 `package.json`，也没有 `npm test`。既有结构检查入口是 `bash scripts/check-home.sh`。

相关文档：[docs/PRODUCT.md](../../../docs/PRODUCT.md)、[docs/DESIGN.md](../../../docs/DESIGN.md)、[docs/THREAT-MODEL.md](../../../docs/THREAT-MODEL.md)。

## 只读与零副作用

本技能只做仓内只读校验：

- 不连外网，不请求 `https://yurkingw.github.io/`，不 `workflow_dispatch`，不调用 GitHub Pages 部署。
- 不启动常驻服务器或端口。
- 不执行 `bash scripts/assemble-site.sh`（该脚本会删除并重写 `_site/`）。
- 不改 `index.html`、`css/home.css`、脚本、工作流或线上配置。
- 不打印任何密钥值；密钥扫描命中时只输出文件名。
- 跑完后工作区不应出现本技能新写的未跟踪文件。`_site/` 若事先已存在，本技能既不创建也不删除。

本技能不授权合并 PR。

## 何时跑

- 开 PR 或更新 PR 之前
- 声称门厅结构检查已经通过之前
- 只改 `docs/` 或本技能时：跑完全部下列 bash 块，确认没有顺带改站点文件

每一个可运行的 bash 块都以 `set -euo pipefail` 开头。任一步失败即停止。

## 1. 既有结构检查、源文件与站内引用

先确认脚本语法，再跑仓库里真实存在的结构检查：

```bash
set -euo pipefail
bash -n scripts/check-home.sh
bash -n scripts/assemble-site.sh
bash scripts/check-home.sh
```

通过：退出码 0，stdout 含 `check-home: ok`。

确认门厅源文件存在，并核对本仓库没有 `package.json`：

```bash
set -euo pipefail
test -f index.html
test -f css/home.css
test -f favicon.svg
test -f fonts/OFL.txt
test -f fonts/cormorant-garamond-latin-400-normal.woff2
test -f fonts/cormorant-garamond-latin-500-normal.woff2
test -f fonts/plus-jakarta-sans-latin-400-normal.woff2
test -f fonts/plus-jakarta-sans-latin-500-normal.woff2
test -f scripts/check-home.sh
test -f scripts/assemble-site.sh
test -f .github/workflows/pages.yml
test -f README.md
test -f .gitignore
if [ -e package.json ]; then
  echo "unexpected package.json"
  exit 1
fi
echo "source files ok"
```

通过：退出码 0，并打印 `source files ok`。

核对 `index.html` 与 `css/home.css` 的本地引用都能落到真实文件。同站子路径 `/x-good-reads/` 与 `/briefings/` 不是本仓库文件，只确认 `href` 仍在：

```bash
set -euo pipefail
python3 - <<'PY'
from pathlib import Path
import re
import sys

root = Path(".").resolve()
html = (root / "index.html").read_text(encoding="utf-8")
css = (root / "css" / "home.css").read_text(encoding="utf-8")

missing = []

def need_file(rel):
    path = root / rel
    if not path.is_file():
        missing.append(rel)

for href in re.findall(r'''(?:href|src)=["']([^"']+)["']''', html):
    if href.startswith(("https://", "http://", "mailto:", "#")):
        continue
    if href in {"/", "/x-good-reads/", "/briefings/"}:
        continue
    if href.startswith("/"):
        missing.append("unexpected root-relative asset " + href)
        continue
    need_file(href)

for url in re.findall(r'''url\(["']?([^"')]+)["']?\)''', css):
    if url.startswith(("https://", "http://", "data:")):
        missing.append("unexpected remote css url " + url)
        continue
    resolved = (root / "css" / url).resolve()
    try:
        resolved.relative_to(root)
    except ValueError:
        missing.append("css url escapes repo " + url)
        continue
    if not resolved.is_file():
        missing.append(str(resolved.relative_to(root)))

for needle in ('href="/x-good-reads/"', 'href="/briefings/"', 'href="css/home.css"', 'href="favicon.svg"'):
    if needle not in html:
        missing.append("missing html reference " + needle)

unsafe = re.compile(r'''(?:href|src)\s*=\s*["']\s*(?:javascript:|data:text/html)''', re.I)
if unsafe.search(html):
    missing.append("unsafe attribute URL in index.html")

if missing:
    print("\n".join(missing))
    sys.exit(1)
print("local asset references ok")
PY
```

通过：退出码 0，并打印 `local asset references ok`。

只读核对组装脚本与 Pages 工作流文本，不执行组装、不部署：

```bash
set -euo pipefail
grep -F 'cp "$root/index.html" "$out/index.html"' scripts/assemble-site.sh >/dev/null
grep -F 'cp "$root/css/home.css" "$out/css/home.css"' scripts/assemble-site.sh >/dev/null
grep -F 'cp "$root/favicon.svg" "$out/favicon.svg"' scripts/assemble-site.sh >/dev/null
grep -F 'fonts/"*.woff2' scripts/assemble-site.sh >/dev/null
grep -F 'fonts/OFL.txt' scripts/assemble-site.sh >/dev/null
grep -F '.nojekyll' scripts/assemble-site.sh >/dev/null
grep -F 'bash scripts/check-home.sh' .github/workflows/pages.yml >/dev/null
grep -F 'bash scripts/assemble-site.sh' .github/workflows/pages.yml >/dev/null
grep -F 'include-hidden-files: true' .github/workflows/pages.yml >/dev/null
grep -F 'contents: read' .github/workflows/pages.yml >/dev/null
grep -F 'pages: write' .github/workflows/pages.yml >/dev/null
grep -F 'id-token: write' .github/workflows/pages.yml >/dev/null
grep -F "github.ref == 'refs/heads/main'" .github/workflows/pages.yml >/dev/null
echo "assemble and pages workflow text ok"
```

通过：退出码 0，并打印 `assemble and pages workflow text ok`。

## 2. 三件套结构与引用路径一致性

确认产品、设计、威胁模型与本技能存在，含约定章节。引用路径只扫描围栏代码块之外的行内反引号，避免代码块里的反引号打乱配对；这些仓内路径必须真实存在。这四份文件也不得含私密本机路径前缀：

```bash
set -euo pipefail
python3 - <<'PY'
from pathlib import Path
import re
import sys

docs = [
    Path("docs/PRODUCT.md"),
    Path("docs/DESIGN.md"),
    Path("docs/THREAT-MODEL.md"),
    Path(".claude/skills/verify/SKILL.md"),
]
for path in docs:
    if not path.is_file():
        print("missing", path)
        sys.exit(1)

product = docs[0].read_text(encoding="utf-8")
design = docs[1].read_text(encoding="utf-8")
threat = docs[2].read_text(encoding="utf-8")
skill = docs[3].read_text(encoding="utf-8")

required = [
    (product, "/project-goals", "docs/PRODUCT.md"),
    (product, "/empirical-research", "docs/PRODUCT.md"),
    (design, "/design-principles", "docs/DESIGN.md"),
    (design, "可机械化约束", "docs/DESIGN.md"),
    (design, "判断原则", "docs/DESIGN.md"),
    (threat, "系统边界与资产", "docs/THREAT-MODEL.md"),
    (threat, "必须守住的红线", "docs/THREAT-MODEL.md"),
    (threat, "明确可接受的风险", "docs/THREAT-MODEL.md"),
    (threat, "密钥、外发白名单与安全自检", "docs/THREAT-MODEL.md"),
]
for text, needle, file in required:
    if needle not in text:
        print("missing section", needle, "in", file)
        sys.exit(1)

required_paths = [
    "index.html",
    "css/home.css",
    "favicon.svg",
    "fonts/OFL.txt",
    "fonts/cormorant-garamond-latin-400-normal.woff2",
    "fonts/cormorant-garamond-latin-500-normal.woff2",
    "fonts/plus-jakarta-sans-latin-400-normal.woff2",
    "fonts/plus-jakarta-sans-latin-500-normal.woff2",
    "scripts/check-home.sh",
    "scripts/assemble-site.sh",
    ".github/workflows/pages.yml",
    "README.md",
    ".gitignore",
    "docs/PRODUCT.md",
    "docs/DESIGN.md",
    "docs/THREAT-MODEL.md",
    ".claude/skills/verify/SKILL.md",
]
missing = [rel for rel in required_paths if not Path(rel).exists()]

def strip_fenced_blocks(text: str) -> str:
    kept = []
    in_fence = False
    for line in text.splitlines(True):
        if line.startswith("```"):
            in_fence = not in_fence
            continue
        if not in_fence:
            kept.append(line)
    return "".join(kept)

cited = set()
for text in (product, design, threat, skill):
    for match in re.finditer(r"`([^`]+)`", strip_fenced_blocks(text)):
        cited.add(match.group(1).strip())

def looks_like_repo_path(value: str) -> bool:
    if not value or "://" in value or "<" in value or "*" in value or " " in value:
        return False
    if value.startswith(("--", "#", "$", "/", "http")):
        return False
    if value.endswith("/"):
        value = value[:-1]
    return bool(
        re.match(r"^(docs|css|fonts|scripts|\.github|\.claude)/", value)
        or value in {
            "index.html",
            "favicon.svg",
            "README.md",
            ".gitignore",
            "package.json",
        }
    )

for value in sorted(cited):
    cleaned = value.rstrip(".,;:")
    if cleaned == "package.json":
        continue
    if not looks_like_repo_path(cleaned):
        continue
    target = cleaned[:-1] if cleaned.endswith("/") else cleaned
    if not Path(target).exists():
        missing.append(cleaned)

# Build private-path prefixes without writing those prefixes as contiguous literals.
prefixes = [
    "/" + "workspace/",
    "/" + "Users/",
    "/" + "home/" + "box/",
]
leaks = []
for path in docs:
    text = path.read_text(encoding="utf-8")
    for prefix in prefixes:
        if prefix in text:
            leaks.append(str(path))
            break

if missing:
    print("cited paths missing:")
    print("\n".join(missing))
    sys.exit(1)
if leaks:
    print("private path prefix in files:")
    print("\n".join(sorted(set(leaks))))
    sys.exit(1)
print("docs structure and cited paths ok", len(cited))
PY
```

通过：退出码 0，并打印 `docs structure and cited paths ok`。缺文件、缺章节、引用了不存在的仓内路径，或四份文件出现私密本机路径前缀时，退出码非 0。泄漏检查只打印文件名。

确认本技能中每个 bash 代码块的首行都是 `set -euo pipefail`：

```bash
set -euo pipefail
python3 - <<'PY'
from pathlib import Path
import sys
text = Path(".claude/skills/verify/SKILL.md").read_text(encoding="utf-8")
blocks = []
lines = text.splitlines()
i = 0
while i < len(lines):
    if lines[i].startswith("```bash"):
        i += 1
        body = []
        while i < len(lines) and not lines[i].startswith("```"):
            body.append(lines[i])
            i += 1
        blocks.append(body)
    i += 1
if not blocks:
    print("no bash blocks")
    sys.exit(1)
bad = 0
for idx, body in enumerate(blocks, 1):
    first = next((row for row in body if row.strip()), "")
    if first != "set -euo pipefail":
        print("bash block", idx, "first line is not set -euo pipefail")
        bad = 1
if bad:
    sys.exit(1)
print("bash blocks start with set -euo pipefail", len(blocks))
PY
```

通过：退出码 0，并打印 `bash blocks start with set -euo pipefail`。

## 3. 密钥与敏感信息卫生

扫描已跟踪或未跟踪的文本，查找常见密钥、PAT 与私钥头形态。模式在运行时拼接，避免本技能正文自身成为命中源。`git grep` 无匹配时退出码为 1，下面的块把它当成通过。命中时只打印文件名，不打印匹配行原文：

```bash
set -euo pipefail
scan_fail=0
scan_one() {
  local pattern="$1"
  local hits=""
  local code=0
  set +e
  hits="$(git grep --untracked -l -I -E "$pattern" -- .)"
  code=$?
  set -e
  if [ "$code" -eq 0 ]; then
    printf '%s\n' "$hits"
    scan_fail=1
  elif [ "$code" -ne 1 ]; then
    echo "git grep failed"
    exit "$code"
  fi
}
scan_one "$(printf '%s%s' 'gh' 'p_[A-Za-z0-9]{20,}')"
scan_one "$(printf '%s%s' 'github_' 'pat_[A-Za-z0-9_]{20,}')"
scan_one "$(printf '%s%s' 'AKI' 'A[0-9A-Z]{16}')"
scan_one "$(printf '%s%s' 'BEGIN (RSA |OPENSSH |EC )?PRIVATE' ' KEY')"
scan_one "$(printf '%s%s' 'xox' '[baprs]-')"
if [ "$scan_fail" -ne 0 ]; then
  echo "secret scan failed; filenames above"
  exit 1
fi
echo "secret scan clean"
```

通过：退出码 0，并打印 `secret scan clean`。失败：只看到文件名列表与 `secret scan failed; filenames above`，然后按泄漏处理，不要把匹配内容贴进日志或 PR。

再确认已跟踪与未跟踪文本不含私密本机路径前缀。同样只报文件名：

```bash
set -euo pipefail
scan_fail=0
scan_prefix() {
  local prefix="$1"
  local hits=""
  local code=0
  set +e
  hits="$(git grep --untracked -l -I -F "$prefix" -- .)"
  code=$?
  set -e
  if [ "$code" -eq 0 ]; then
    printf '%s\n' "$hits"
    scan_fail=1
  elif [ "$code" -ne 1 ]; then
    echo "git grep failed"
    exit "$code"
  fi
}
scan_prefix "$(printf '%s%s' '/' 'workspace/')"
scan_prefix "$(printf '%s%s' '/' 'Users/')"
scan_prefix "$(printf '%s%s%s' '/' 'home/' 'box/')"
if [ "$scan_fail" -ne 0 ]; then
  echo "private path scan failed; filenames above"
  exit 1
fi
echo "private path scan clean"
```

通过：退出码 0，并打印 `private path scan clean`。

## 4. 工作区范围

```bash
set -euo pipefail
echo "git status --short"
git status --short
echo "git diff --stat main"
git diff --stat main
porcelain="$(git status --short)"
if printf '%s\n' "$porcelain" | grep -E '^\?\?' >/dev/null; then
  echo "untracked files present"
  exit 1
fi
echo "git hygiene ok"
```

通过：

- 打印 `git status --short` 与 `git diff --stat main`。
- 没有未跟踪文件。`_site/`、`shots/`、`.playwright-mcp/` 已被 `.gitignore` 忽略，不应出现在 short status 中。
- 提交之后 short status 应为空。
- 若任务声明只改文档与本技能，则 `git diff --stat main` 只应包含 `docs/` 与 `.claude/skills/` 下的文件。日常门厅改动可以列出 `index.html`、`css/home.css` 等站点文件，但仍须没有未跟踪脏文件。

## 明确不在本技能内

- 不跑 `bash scripts/assemble-site.sh`，不检查 `_site/` 是否刚被写出。
- 不打开浏览器，不做公网 200 抽检。
- 不调用 GitHub Pages 部署。

## 声称完成之前

- 第 1 节 `bash scripts/check-home.sh` 退出码 0，并看到 `check-home: ok`
- 源文件、站内引用、工作流文本检查退出码 0
- 第 2 节三件套标记、引用路径、bash 块首行检查退出码 0
- 第 3 节密钥扫描与私密路径扫描退出码 0，且输出不含匹配行原文
- 第 4 节无未跟踪脏文件
- 用中文回报：每条命令、退出码、原始输出
