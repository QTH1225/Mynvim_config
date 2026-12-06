# Mynvim_config

面向**学术论文写作（LaTeX / Markdown / Zotero 文献工作流）**与**日常代码开发**的模块化 Neovim 配置。基于 `lazy.nvim` 与 **Neovim 0.12+** 原生 LSP 接口构建，确保在 **Linux** 与 **Windows** 双平台上拥有完全一致的快捷键、纯黑视觉表现与写作工作流。

---

## 一、设计理念与核心特性

1. **Linux 与 Windows 用法 100% 统一**
   - 双端共享同一套按键映射、插件锁版本（`lazy-lock.json`）与 LF 行尾规范（`.gitattributes`）。
   - 自动识别操作系统并无感适配底层工具链：输入法切换（Linux `fcitx5-remote` / Windows `im-select.exe`）、LaTeX PDF 双向同步阅读器（Linux `Zathura` / Windows `SumatraPDF`）、Zotero 数据库直连与 LSP 可执行文件路径解析。
2. **专注型纯黑视觉体验**
   - 采用深度定制的 **`catppuccin-mocha` 纯黑（`#000000`）主题**，统一编辑器正文、文件树、浮动窗口与极细分隔线配色。
   - 内置轻量级**当前行视觉聚焦引擎（`cursor_focus.lua`）**：自动将当前活动窗口中非光标所在行的文字柔化降暗至 59% 对比度，使视线自然聚焦在正在编辑的句子或代码行。
3. **克制、流畅的纯源码编辑体验**
   - 已移除打字过程中自动触发的数学公式自动展开（autosnippets）以及终端内的公式折叠/图片渲染（`math-conceal` / `VimTeX conceal`），杜绝中英文与公式混排时的误触发及大文档卡顿，保持 Linux 与 Windows 体验一致。
   - 保留显式按键（`<Tab>` / `<S-Tab>` / `<CR>`）控制的 LSP 智能补全、`friendly-snippets` 代码片段及 `\alpha` 等 LaTeX 数学符号补全。
4. **完整的科研写作闭环**
   - **LaTeX**：`VimTeX` + `latexmk` 持续编译 + Treesitter 源码高亮 + SyncTeX 正反向跳转 + `texlab` 智能诊断。
   - **Markdown**：`live-preview.nvim` 零 Node 依赖浏览器实时预览 + `marksman` 语法导航。
   - **文献与插图**：`zotcite` 直读本地 `~/Zotero/zotero.sqlite` 免导出引用 + `telescope-bibtex` 检索 `.bib` 文献库 + `img-clip.nvim` 剪贴板截图一键落盘生成插图代码。

---

## 二、目录结构

```text
nvim/
├── init.lua                        # 入口文件：加载核心模块 + 双平台输入法异步自动切换
├── .gitattributes                  # 强制统一 LF 行尾，防止跨系统 Git 换行符冲突
├── lazy-lock.json                  # 插件版本锁定文件，保证双端环境完全一致
├── stylua.toml                     # Lua 代码格式化规范（2 空格缩进、120 列宽）
└── lua/
    ├── config/
    │   ├── options.lua             # 基础编辑器选项（缩进、软换行、剪贴板、Leader 键）
    │   ├── keymaps.lua             # 通用全局快捷键映射
    │   ├── lazy.lua                # lazy.nvim 插件管理器自动引导与性能设置
    │   └── cursor_focus.lua        # 当前行高亮聚焦与非当前行动态柔化降暗
    └── plugins/
        ├── colorscheme.lua         # Catppuccin Mocha 纯黑 (#000000) 主题定制
        ├── lualine.lua             # 底部状态栏
        ├── bufferline.lua          # 顶部 Buffer 标签页栏（集成 LSP 诊断角标）
        ├── nvim-tree.lua           # 侧边栏文件资源管理器
        ├── rainbow-delimiters.lua  # 基于语法树的七色彩虹括号高亮
        ├── mason.lua               # LSP 与外部工具包管理器界面
        ├── mason-lspconfig.lua     # 自动确保安装 lua_ls / texlab / marksman
        ├── lsp.lua                 # Neovim 0.11+ 原生 vim.lsp.config 语言服务器配置
        ├── treesitter.lua          # 17 种语言语法树高亮、缩进与 :TSInstallTutorial 命令
        ├── cmp.lua                 # nvim-cmp 自动补全 + LuaSnip + LaTeX 符号源
        ├── autopairs.lua           # 括号/引号智能配对与 <Alt-e> 快速包裹
        ├── vimtex.lua              # LaTeX 编译与 Zathura/SumatraPDF 联动（纯源码，无公式隐藏）
        ├── markdown-preview.lua    # Markdown 浏览器实时预览 (live-preview.nvim)
        ├── zotcite.lua             # Zotero 本地 SQLite 数据库直连文献引用
        ├── img-clip.lua            # 系统剪贴板图片一键保存至 assets/ 并插入模板
        ├── telescope.lua           # 模糊搜索中心 + BibTeX 检索 + 主题实时预览切换
        ├── gitsigns.lua            # 行号栏 Git 增删改标记
        ├── lazygit.lua             # Neovim 内置浮动窗口调用 LazyGit
        ├── comment.lua             # gcc / gc 快速语义注释
        └── tmux-navigator.lua      # Neovim 分屏与 Tmux 窗格无缝跳转
```

---

## 三、详细配置清单（配置了哪些功能）

### 1. 核心选项与编辑体验（`lua/config/options.lua`）
- **行号与标尺**：同时开启绝对行号（`number`）与相对行号（`relativenumber`），方便按行跳转；固定开启左侧符号列（`signcolumn = "yes"`），避免诊断或 Git 标记出现时文本左右晃动。
- **缩进规范**：全局采用 **2 空格软缩进**（`tabstop = 2`, `shiftwidth = 2`, `expandtab = true`, `autoindent = true`）。
- **长文写作换行优化**：开启软换行（`wrap = true`）、按单词边界折行不断词（`linebreak = true`）以及折行后保持缩进对齐（`breakindent = true`），非常适合阅读与撰写 LaTeX / Markdown 长段落。
- **系统互通**：默认打通系统剪贴板（`clipboard = "unnamedplus"`），Neovim 内复制粘贴直接与操作系统互通；开启全模式鼠标支持（`mouse = "a"`）；新分屏默认向右、向下展开（`splitright`, `splitbelow`）；搜索默认忽略大小写，输入含大写字母时自动转为精确大小写匹配（`ignorecase` + `smartcase`）。
- **主键定义**：`<leader>` 与 `<localleader>` 均统一设为空格键 **`<Space>`**。

### 2. 界面美化与专注渲染
- **纯黑主题（`colorscheme.lua`）**：基于 `catppuccin/nvim`（`mocha` 风格），将 `base`、`mantle`、`crust`、`Normal`、`NormalFloat`、`SignColumn` 及 `NvimTree` 背景全部覆写为纯黑 `#000000`，窗口分割线设为低调深灰 `#262626`。支持按 `<Space>ft` 呼出带实时预览的主题切换面板。
- **非当前行柔化聚焦（`cursor_focus.lua`）**：利用 Neovim 原生 `nvim_set_decoration_provider` 接口，仅对当前正在编辑的正文窗口生效：将光标所在行之外的所有行文字与背景按 `0.59` 权重混色柔化（`CursorLineDim`），并根据主题强调色自动计算柔和的当前行背景条，有效减轻长篇论文与代码阅读时的视觉疲劳。
- **状态栏、标签栏与文件树**：
  - `lualine.nvim`：底部展示当前编辑模式、Git 分支、LSP 状态与文件信息；
  - `bufferline.nvim`：顶部展示已打开文件标签及 LSP 错误/警告数量，左侧自动为 `NvimTree` 预留 `"File Explorer"` 标题偏移；
  - `nvim-tree.lua`：完全接管内置 `netrw`，`<Space>e` 随时开关项目目录树，并将 `git.timeout` 调整为 `2000ms` 避免 Windows 大仓库下误报超时；
  - `rainbow-delimiters.nvim`：通过 Treesitter 为多层嵌套括号与 Lua 代码块提供七色区分高亮。

### 3. Linux / Windows 双端输入法自动记忆切换（`init.lua`）
- **一致的交互逻辑**：
  - 启动进入 Neovim（`VimEnter`）或退出插入模式回到普通模式（`InsertLeave`）时，自动切回英文输入法，并记录退出前是否处于中文状态；
  - 再次进入插入模式（`InsertEnter`）时，若上一次离开插入模式时是中文，则自动恢复为中文输入法；若上次是英文则保持英文。
  - 全程采用 `vim.system` **异步非阻塞调用**，按 `jk` 或 `<Esc>` 退回普通模式时零延迟，且在 `--headless` 无界面模式下自动跳过。
- **底层驱动适配**：
  - **Linux**：自动检测并调用 `fcitx5-remote`；
  - **Windows**：自动按优先级搜索 `PATH` 中的 `im-select`、Scoop 安装路径、`stdpath("data")/tools/im-select.exe` 及自定义工具目录，使用美式键盘布局码 `1033` 作为默认英文态。

### 4. LSP 语言服务与语法树（`mason` + `lsp.lua` + `treesitter.lua`）
- **原生 LSP 架构（无弃用警告）**：由 `mason.nvim` 与 `mason-lspconfig.nvim` 自动确保安装三款核心语言服务器，并由 `lsp.lua` 通过 **Neovim 0.11 原生 `vim.lsp.config` / `vim.lsp.enable`** 启动：
  - **`lua_ls`**：自动注入 `$VIMRUNTIME` 库路径与 `vim` 全局变量声明，开启 `workspace_required = false`（打开单个 `.lua` 配置文件即可获得完整补全与诊断）；自动兼容固定版本二进制、Mason 安装包（Windows `.cmd` / Linux 二进制）与系统命令。
  - **`texlab`**：作用于 `tex`、`plaintex`、`bib`，提供 LaTeX 环境/宏命令补全、`\cite` 与 `\ref` 补全跳转及语法诊断。
  - **`marksman`**：作用于 `markdown`，提供章节标题补全、文档内交叉链接检查与大纲符号支持。
- **Treesitter 语法树（`treesitter.lua`）**：
  - 预置 **17 种语言解析器**：`vim`, `vimdoc`, `bash`, `c`, `cpp`, `javascript`, `json`, `lua`, `python`, `typescript`, `tsx`, `css`, `rust`, `latex`, `markdown`, `markdown_inline`, `yaml`。
  - 提供自定义命令 **`:TSInstallTutorial`** 一键安装上述全部语法解析器。
  - **纯 Treesitter 高亮**：`.tex` 与 `.md` 统一使用 Treesitter 进行原生源码语法高亮与缩进，不叠加 Vim 传统 conceal 折叠。

### 5. 自动补全与括号配对（`cmp.lua` + `autopairs.lua`）
- **`nvim-cmp` 补全引擎**：
  - 常规代码补全源：`nvim_lsp` → `luasnip` → `path` → `buffer`；
  - `markdown` / `tex` / `plaintex` 专属扩展：额外启用 `cmp-latex-symbols`（输入 `\alpha`、`\leq` 等可检索补全 LaTeX 数学命令），并通过 `luasnip.filetype_extend("markdown", { "tex" })` 让 Markdown 共享 `friendly-snippets` 中的 LaTeX 常用模板。
  - **禁用自动展开**：显式设置 `enable_autosnippets = false`，仅在按下 `<Tab>` 或 `<CR>` 时展开代码片段或确认候选项，保证纯正稳定的打字手感。
- **`nvim-autopairs` 智能括号**：基于语法树判断上下文闭合括号/引号；支持插入模式下按 **`<Alt-e>`** 快速将后续文本包裹进括号内；针对 `tex` 文件专门禁用了补全确认后自动追加括号的行为，防止干扰 LaTeX 命令。

### 6. 科研论文写作套件（LaTeX + Markdown + Zotero + 贴图）
- **LaTeX 工作流（`vimtex.lua`）**：
  - 默认使用 `latexmk` 引擎后台持续编译；设置 `vimtex_quickfix_mode = 0`，编译存在警告或小错误时不强行弹出报错窗打断写作（需要时可按 `<Space>le` 查看）。
  - 显式禁用 VimTeX 的传统语法与公式隐藏（`vimtex_syntax_enabled = 0`、`vimtex_syntax_conceal_disable = 1`），全程以清晰纯源码编辑，避免与 Treesitter 冲突。
  - **双平台 PDF 阅读器同步**：
    - **Linux**：自动检测并启用 `zathura_simple` 对接 `Zathura`；
    - **Windows**：自动检索并调用 `SumatraPDF.exe`（支持 `-reuse-instance` 单窗口复用与 `-forward-search` 正向跳转到 PDF 对应行）。
- **Markdown 浏览器实时预览（`markdown-preview.lua`）**：
  - 按 `<Space>mp` 启动纯 Lua 编写的 `live-preview.nvim`（无需安装 Node.js / Yarn），在浏览器中实时查看完整的 Markdown 排版与 LaTeX 公式渲染；即使打开当前工作区之外的独立 `.md` 文件也能自动切换动态根目录正常预览。
  - 终端编辑区保持纯源码零渲染开销，长篇含大量公式的笔记滚动与编辑丝滑流畅。
- **Zotero 与 BibTeX 双重文献引用（`zotcite.lua` + `telescope.lua`）**：
  - **`zotcite`**：直接通过 Python `sqlite3` 读取本地 `~/Zotero/zotero.sqlite`（Linux 与 Windows 默认路径完全一致，且自动区分 Linux `python3` 与 Windows `python` 以避开微软商店假可执行文件别名），无需手动导出 `.bib` 即可在 `markdown`、`tex`、`quarto`、`typst` 中检索插入 Zotero 库文献。
  - **`telescope-bibtex`**：按 `<Space>bc` 对当前工程内的 `.bib` 文件按作者（`author`）、年份（`year`）、标题（`title`）或引用键（`label`）模糊搜索并插入引用。
- **剪贴板截图一键落盘（`img-clip.lua`）**：
  - 截图后在 Neovim 中按 **`<Space>p`**，自动在当前文档同级目录创建 `assets/` 文件夹，默认以时间戳 `%Y-%m-%d-%H-%M-%S.png` 命名（弹窗可改名）：
    - 在 **Markdown** 中自动插入 URL 编码后的 `![光标位置](assets/xxx.png)`；
    - 在 **LaTeX** 中自动插入完整 `\begin{figure}[htbp] ... \includegraphics[width=0.8\textwidth]{...} \caption{光标位置} \label{fig:...} \end{figure}` 环境。

### 7. 搜索、版本控制与终端协同
- **`telescope.nvim`**：提供文件检索、基于 `ripgrep` 的全局实时文本搜索、已打开 Buffer 检索、帮助文档检索、BibTeX 检索与主题实时预览。
- **`gitsigns.nvim` + `lazygit.nvim`**：编辑区左侧实时标记代码行增（`+`）、改（`~`）、删（`_`），按 **`<Space>gg`** 直接在悬浮窗打开完整的 `LazyGit` 交互式面板完成暂存、提交、分支切换与推送。
- **`Comment.nvim` & `vim-tmux-navigator`**：`gcc` / `gc` 快速切换单行或多行注释；在 Tmux 环境下支持跨窗格导航。

---

## 四、快捷键速查表（Linux 与 Windows 完全一致）

> **说明**：本配置中 `<leader>` 与 `<localleader>` 均为空格键 **`<Space>`**。

### 1. 基础编辑与模式切换
| 快捷键 | 模式 | 功能说明 |
| :--- | :---: | :--- |
| `jk` | Insert | 快速退出插入模式回到 Normal 模式（并自动切回英文输入法） |
| `J` / `K` | Visual | 将选中的多行整体向下 / 向上移动并自动对齐缩进 |
| `gcc` | Normal | 注释 / 取消注释当前行 |
| `gc` | Visual | 注释 / 取消注释选中代码块 |
| `<Space>nh` | Normal | 清除搜索关键词高亮（`:nohl`） |
| `<Alt-e>` | Insert | `nvim-autopairs` 快速将右侧文本包裹进括号/引号 |

### 2. 窗口分屏、Buffer 与文件树
| 快捷键 | 模式 | 功能说明 |
| :--- | :---: | :--- |
| `<Space>sv` | Normal | 垂直分屏（向右新建窗口） |
| `<Space>sh` | Normal | 水平分屏（向下新建窗口） |
| `<Space>h` / `<Space>l` | Normal | 将光标焦点切换到左 / 右分屏窗口 |
| `<C-j>` / `<C-k>` | Normal | 在上 / 下分屏窗口（或 Tmux 窗格）间切换焦点 |
| `<C-h>` / `<C-l>` | Normal | 切换到上一个 / 下一个顶部 Buffer 标签页 |
| `<Space>e` | Normal | 打开 / 关闭左侧 `NvimTree` 文件目录树 |

### 3. Telescope 全局搜索与外观
| 快捷键 | 模式 | 功能说明 |
| :--- | :---: | :--- |
| `<Space>ff` | Normal | 按文件名模糊查找文件（`find_files`） |
| `<Space>fg` | Normal | 全局全文正则搜索（`live_grep`，需安装 `ripgrep`） |
| `<Space>fb` | Normal | 搜索并切换已打开的 Buffer（`buffers`） |
| `<Space>fh` | Normal | 搜索 Neovim 官方帮助文档（`help_tags`） |
| `<Space>ft` | Normal | 实时预览并切换配色主题（`colorscheme`） |
| `<Space>gg` | Normal | 在浮动窗口中打开 `LazyGit` |

### 4. 自动补全菜单（Insert 模式）
| 快捷键 | 模式 | 功能说明 |
| :--- | :---: | :--- |
| `<Tab>` | Insert / Select | 补全菜单可见时选下一项；否则展开或跳转到下一个代码片段占位符 |
| `<S-Tab>` | Insert / Select | 补全菜单可见时选上一项；否则跳回上一个代码片段占位符 |
| `<CR>` | Insert | 确认选中当前补全项 |
| `<C-e>` | Insert | 取消并关闭当前补全弹窗 |
| `<C-b>` / `<C-f>` | Insert | 在补全悬浮文档预览窗中向上 / 向下滚动 |

### 5. 学术论文写作专属快捷键（LaTeX / Markdown / Zotero / 贴图）
| 快捷键 | 适用文件 | 功能说明 |
| :--- | :---: | :--- |
| `<Space>ll` | `tex` | 启动 / 停止 `VimTeX` (`latexmk`) 持续自动编译 |
| `<Space>lv` | `tex` | 正向同步搜索：在 Zathura (Linux) / SumatraPDF (Win) 中定位到当前光标对应 PDF 位置 |
| `<Space>lk` | `tex` | 停止当前正在运行的 `latexmk` 编译任务 |
| `<Space>le` | `tex` | 打开 / 关闭 LaTeX 编译错误与警告窗口（Quickfix） |
| `<Space>lc` | `tex` | 清理 `latexmk` 生成的中间辅助文件（`.aux`, `.log`, `.bbl` 等） |
| `<Space>lt` | `tex` | 打开 LaTeX 章节目录大纲侧边栏（TOC） |
| `dse` / `cse` | `tex` | 删除 / 修改外层 LaTeX 环境（`\begin{...}...\end{...}`） |
| `dsc` / `csc` | `tex` | 删除 / 修改当前 LaTeX 命令（如 `\textbf{...}`） |
| `ts$` / `tsd` | `tex` | 在行内公式 `$...$` 与行间公式 `\[...\]` 之间切换 / 切换括号 `\left...\right` |
| `<Space>mp` | `markdown` | 在浏览器中启动当前 Markdown 文档的实时同步预览（`LivePreview`） |
| `<Space>bc` | 全局 | 使用 Telescope 模糊检索当前项目的 `.bib` 文献库并插入引用 |
| `<C-x><C-b>` | Insert (`md` / `tex` 等) | `zotcite` 从本地 Zotero 数据库模糊补全并插入文献引用键 |
| `<Space>zi` / `<Space>za` | `md` / `tex` 等 | `zotcite` 查看光标下引用键的简略 / 完整文献信息 |
| `<Space>zo` / `<Space>zb` | `md` / `tex` 等 | `zotcite` 打开该文献的 PDF 附件 / 插入该文献的摘要笔记 |
| `:Zseek <关键词>` | 命令模式 | `zotcite` 按关键词检索本地 Zotero 文献库 |
| `<Space>p` | `md` / `tex` 等 | 将剪贴板中的截图保存至 `./assets/` 并自动插入 Markdown 或 LaTeX `figure` 代码 |

---

## 五、Linux 与 Windows 安装部署指南

### 1. 通用前置要求
- **Neovim `>= 0.12.4`**（配置使用原生 `vim.lsp.config` / `vim.lsp.enable`、`nvim_set_hl` 0.12 API，且锁定版本的 `vimtex` 要求 ≥ 0.12.4、`zotcite` 要求 ≥ 0.11.5）
- **Git** 与 **C 编译器**（`gcc` / `clang` / `zig`）及 `tree-sitter` CLI（供 `nvim-treesitter` `main` 分支编译语法解析器，也可通过 `:MasonInstall tree-sitter-cli` 安装）
- **SQLite3**（`sqlite3` 命令行工具，供 `zotcite` 直连读取 `~/Zotero/zotero.sqlite`）
- **Nerd Font 字体**（如 `FiraCode Nerd Font`、`JetBrainsMono Nerd Font` 或 `Maple Mono NF`，用于正常显示文件树与状态栏图标）

---

### 2. Linux 环境部署

#### （1）安装外部工具依赖
以 Arch Linux / Ubuntu 为例：

```bash
# Arch Linux
sudo pacman -S neovim git base-devel ripgrep fd lazygit python sqlite \
  fcitx5 texlive-basic texlive-latexextra texlive-binextra zathura zathura-pdf-mupdf \
  wl-clipboard xclip

# Ubuntu / Debian (请确保安装 Neovim >= 0.12.4 官方包或 AppImage)
sudo apt install git build-essential ripgrep fd-find lazygit python3 sqlite3 \
  fcitx5 texlive-full latexmk zathura wl-clipboard xclip
```
- **依赖用途说明**：
  - `ripgrep`：驱动 `<Space>fg` 全文搜索；
  - `sqlite3`：驱动 `zotcite` 直连本地 Zotero 数据库；
  - `fcitx5`：提供 `fcitx5-remote` 实现中英文输入法自动切换；
  - `texlive` + `latexmk` + `zathura`：LaTeX 自动编译与 PDF 正反向跳转；
  - `wl-clipboard`（Wayland）或 `xclip`（X11）：支持系统剪贴板互通与 `<Space>p` 截图粘贴。

#### （2）克隆配置仓库
```bash
# 备份原有配置（如有）
mv ~/.config/nvim ~/.config/nvim.bak 2>/dev/null

# 克隆本仓库
git clone https://github.com/QTH1225/Mynvim_config.git ~/.config/nvim
```

---

### 3. Windows 环境部署

#### （1）安装外部工具依赖（PowerShell）
推荐使用 `winget` 或 `scoop` 安装：

```powershell
# 核心编辑器与检索/Git 工具
winget install Neovim.Neovim Git.Git BurntSushi.ripgrep.MSVC JesseDuffield.lazygit Python.Python.3.12

# C/C++ 语法树编译工具（若未安装 MinGW/MSVC，安装 Zig 即可供 Treesitter 自动调用）
winget install zig.zig

# PDF 阅读器（用于 LaTeX SyncTeX 正反向搜索）
winget install SumatraPDF.SumatraPDF
```

- **Windows 输入法自动切换工具 `im-select.exe`**：
  - 通过 Scoop 安装：`scoop bucket add extras; scoop install im-select`；
  - 或下载 `im-select.exe` 放入系统 `PATH` 目录，或放置于 `$env:LOCALAPPDATA\nvim-data\tools\im-select.exe`（配置会自动扫描识别）。
- **LaTeX 发行版**：安装 **TeX Live**（或 MiKTeX + Strawberry Perl 以提供 `latexmk`）。

#### （2）克隆配置仓库（PowerShell）
```powershell
# 备份原有配置（如有）
if (Test-Path "$env:LOCALAPPDATA\nvim") {
  Move-Item "$env:LOCALAPPDATA\nvim" "$env:LOCALAPPDATA\nvim.bak"
}

# 克隆本仓库到 Windows 标准路径
git clone https://github.com/QTH1225/Mynvim_config.git "$env:LOCALAPPDATA\nvim"
```

#### （3）配置 SumatraPDF 双击反向跳回 Neovim（可选）
打开 SumatraPDF → **设置（Settings）** → **选项（Options）**，在最底部 **设置反向搜索命令行（Set inverse search command-line）** 中填入：
```text
nvim --headless -c "VimtexInverseSearch %l '%f'"
```
此后在 SumatraPDF 中双击任意段落即可直接令 Neovim 光标跳回对应的 `.tex` 源码行。

---

### 4. 首次启动初始化（双平台相同）

1. 在终端运行 `nvim`，首次打开会自动克隆 `lazy.nvim` 并按照 `lazy-lock.json` 安装全部插件。
2. 等待底部或弹窗提示 Mason 自动安装完 `lua_ls`、`texlab`、`marksman`（也可随时输入 `:Mason` 查看状态）。
3. 在 Neovim 命令模式执行以下命令，一键下载并编译本配置所需的全部 17 种 Treesitter 语法解析器：
   ```vim
   :TSInstallTutorial
   ```
4. 重启一次 `nvim` 即可开始使用。
