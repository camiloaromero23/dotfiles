# Neovim configuration spec

Camilo's Neovim setup: **what** exists and **why**, never how — the Lua is the agent's job.

The target is `vim.pack`, Neovim's built-in plugin manager: no distribution, no third-party manager, no imported config layer, no bootstrap. Servers start with `vim.lsp.enable`, configured per server in `after/lsp/<name>.lua`; messages and the command line are the built-in `ui2`; reloading is `:restart`. It needs Neovim 0.12 or newer (0.1). The config root is `~/dotfiles/neovim-spec/.config/nvim/`, stowed to `~/.config/nvim` and run as ordinary `nvim` (8.4); the previous config in `~/.config/nvim-old` is kept untouched and reachable as `nvim-old`, reference only: nothing is imported from it.

It is **agent input, not a tutorial**: implement the step you are named, nothing else.

A value below is decided today or marked as chosen in the step that introduces it; new features are separate named steps, one keymap each.

## How to use this with an agent

- Name one step. The agent implements **only** that step and adds nothing beyond it.
- Self-checks, nothing more: `nvim --headless +qa` (starts without errors) and `:verbose map <key>` (mapping exists at the expected key).
- No test projects, no UI driving: the human verifies behavior after a reload.
- Human loop: `:wa` (unsaved buffers block a restart; `:restart +qall!` discards them instead), `:restart`, verify by hand, review and commit in the dotfiles repo.
- Run the agent in a separate terminal, never in a `:terminal` buffer — `:restart` kills it.
- After a step that adds a plugin, `vim.pack` reports a pending install; confirm it.

## 0. Prerequisites

### 0.1 Neovim

- 0.12 or newer: that is where `vim.pack`, `vim.lsp.enable`, `after/lsp/<name>.lua`, `ui2` and `:restart` land.
- Nightly, installed by mise: the one deliberately unpinned input beside the pinned plugin revisions, bought for early access to those built-ins.
- `Verify:` run `:help vim.pack` and `:lua =vim.version()` before the first step; if either fails, the stack is unavailable and the step stops.

### 0.2 CLI tools

| Tool | Role |
| --- | --- |
| git | fetches the plugin revisions `vim.pack` installs; holds the config repo |
| tree-sitter CLI + C compiler | builds parsers from source on the treesitter `main` branch |
| curl and tar | parser and prebuilt-binary downloads |
| Node.js + npm | installs most servers and formatters |
| python3 ≥ 3.10 | builds Mason's pypi packages; `black` refuses to install on an older interpreter |
| ripgrep | backs text search, including the `.env` picker |
| fd | not named in any file of this config; the primary file finder is fff, which walks the filesystem itself. Needed only if a kept picker shells out to it — decided in that step |
| lazygit | the git UI (6.3) |
| git-delta | diff renderer inside lazygit and picker previews |
| stylua | formats the config's own Lua (1.1) |

### 0.3 Font

- No Nerd Font is installed and none is required: the terminal renders the Nerd Font glyphs itself.
- The icons in the statusline, bufferline, completion menu and signs come from that terminal layer, not from a font installed on the host.
- `Why:` the glyphs are already drawn by the terminal, so a host font would add an install prerequisite and change nothing on screen.

### 0.4 Git

- `~/dotfiles/neovim-spec/` holds this spec and the config together: one commit carries a behavior with the plugin revisions it needs; nothing generated belongs in either tree, and scratch and local-data paths stay ignored.
- `~/.config/nvim-old` is the previous config's git repository, read-only: read its files, never edit them.

## 1. Foundation

### 1.1 Layout

- `init.lua` is the entry point: it loads the option, keymap, autocmd and plugin modules and nothing else.
- `vim.pack` manages plugins: no manager to clone, no bootstrap step from a fresh machine to a working config (`Verify:` `:help vim.pack`).
- One file per concern — options, keymaps, autocmds, LSP helpers, user icons — and plugins grouped by topic under `lua/plugins/`.
- Plugin files, one topic each: `blink`, `lsp`, `snacks`, `gitsigns`, `lualine`, `mini`, `ui`, `utils`, `formatting`, `diagnostics`, `bufferline`, `fff`, `harpoon`, `todos`, `rainbow`, `treesitter`, `treesj`, `template-string`, `render-markdown`, `nvim-lint`, `nvim-highlight-colors`, `package-info`, `supermaven`, `grug`, `bullets`, `tsc`, `undotree`, `diffview`.
- stylua owns Lua formatting: 2 spaces, 120 columns, no call parentheses. Every plugin resolves to one revision recorded beside this spec, so a rebuild elsewhere reproduces the set; file name and format are the implementation's choice (`Verify:` `:help vim.pack`).
- `Why:` one file per concern keeps a step's diff small and reviewable.
- Do not restructure this layout unless a step says so.

### 1.2 Options

| Setting | Value |
| --- | --- |
| leader / local leader | Space / backslash |
| indent | 2 spaces: `tabstop`, `shiftwidth`, `softtabstop` 2, `expandtab`, `smartindent` |
| `signcolumn` | always on |
| `number` / `relativenumber` | both on — the cursor line shows its absolute number, the others their distance from it |
| `wrap` / `linebreak` | off / on — lines scroll sideways instead of wrapping |
| `laststatus` | 3 — one global statusline |
| `ruler` / `showmode` / `showcmd` | off |
| `scrolloff` / `sidescrolloff` | 8 / 8 |
| `updatetime` / `timeoutlen` | 50 / 250 |
| `undofile` | on |
| `hlsearch` | off |
| `clipboard` | `unnamedplus` — yanks, deletes and pastes use the system clipboard |
| `whichwrap` | extended to `<,>,[,],h,l` |
| `list` / `listchars` | on, with the default `tab:> `, `trail:-`, `nbsp:+` — a tab shows `> `, each trailing space `-` |
| `cursorline` | on — the current line is painted |
| `virtualedit` | `block` — a blockwise selection keeps its rectangle past the end of a short line |
| `fillchars` | custom fold and diff glyphs |
| `.env.*` filetype | `dotenv` |
| spell | `en` and `es` |
| snacks animations | off |

- `Why:` `updatetime` 50 makes hover react immediately, while blame renders on its own `delay` (6.1) and never reads it; `timeoutlen` 250 keeps sequenced mappings from feeling sticky.

### 1.3 Core keymaps

| Keys | Action |
| --- | --- |
| `jk`, `kj`, `jj` | escape from insert |
| `<leader>w` | save, forcing a write when the buffer is read-only |
| `<leader>q` / `<leader>Q` | quit the window, asking `You have unsaved changes. Quit anyway? (y/n) ` and quitting only on `y` / quit every window, discarding changes |
| `<leader>-` | open the file explorer (3.4) at the current file, in that file's own directory |
| Alt+arrows | resize windows, 2 cells per press |
| `<M-j>` / `<M-k>` | move the line, or the visual selection, down / up, a count moving that many lines and the buffer edge stopping it — normal, insert and visual mode |
| `<C-q>` | toggle the quickfix list, normal mode only |
| `<C-d>`, `<C-u>`, `n`, `N` | scroll or jump keeping the cursor centered, `n` and `N` opening the folds at the match |
| `J` | join lines without moving the cursor |
| `j` / `k`, `<Down>` / `<Up>` | move by display line when there is no count, by real line with one — normal and visual mode |
| `dh`, `dl` | diff mode: take the left / right version |
| `<leader>8` | pre-fill a whole-file replace for the word under the cursor: case-sensitive `gI`, cursor at the end of the replacement |
| `<leader>p` (visual) | paste without clobbering the yank register |
| `<leader>/` | toggle a comment through `gc`: `gcl` on the line, the selection in visual mode |
| q (panel buffers only) | close help, quickfix, grug-far and diagnostics panels |

- `Why:` `<leader>/` for comments keeps `gc` free for operators.
- This table lists the core mappings that exist today; plugin mappings live in that plugin's section. Nothing arrives from anywhere else, and `<leader>qq` is not defined.
- A step that introduces a mapping names its key there and adds its row in the same step.
- Do not add a keymap no step names; check for a clash with `:verbose map <key>` first.

### 1.4 Buffers and windows

- Tabs are the buffers the tabline shows (2.4); there is no separate tabpage mapping.
- `<leader>c` closes the active tab; `<leader>bw` closes every **other** tab; `<leader>bf` picks a tab.
- `H` / `L` go to the previous / next tab, in the order the tabline draws them, superseding the built-in top and bottom of screen motions.
- `<C-hjkl>` navigates windows; in terminal mode the same four keys leave terminal-insert mode first, so the window they land in takes normal commands.

### 1.5 Autocmds and user commands

- Seven custom autocmd groups: one refreshes code lenses in **markdown buffers only**, when an attached client supports lenses — global code lenses are off (5.3); another builds the file finder's native library on install and update (3.1), so a fresh machine needs no manual step; the third gives the special buffers that are not files — help, checkhealth, quickfix, grug-far, startuptime and the gitsigns blame panels — a buffer-local `q` that closes the window and deletes the buffer, so every real buffer keeps `q` for macro recording; the fourth starts Treesitter highlighting and indent on `FileType`, but only for a language whose parser is installed (4.1); the fifth lints the buffer on `BufWritePost` (5.6), because the linter runner is pull-based and nothing would ever ask it; and the sixth sets `package-info`'s five buffer-local `<leader>D*` keys when a `package.json` buffer is entered (8.2), so those keys exist there and nowhere else; and the seventh highlights the yanked region briefly on `TextYankPost` using the base configuration's `IncSearch` highlight group. One user command, `:DailyNote [offset]`, creates or opens an Obsidian daily note from a vault template.
- The vault lives at `~/Library/Mobile Documents/iCloud~md~obsidian/Documents/notes`: daily notes are `01-daily/YYYY-MM-DD-weekday.md`, created from `Templates/Daily Note.md` with its `{{date:YY-MM-DD-dddd}}` placeholder filled in. The optional offset is a whole number of days: `-1` is yesterday, `1` is tomorrow, empty is today.

### 1.6 Restarting the config

- `:restart` reloads and restores windows, tabs and buffers: the target's reload path. An unsaved buffer blocks it, and `:restart +qall!` discards instead.
- `ZR` is Neovim's own builtin key for `:restart`, so there is no binding step to write.
- Open-all-folds is `zR`, untouched, which is what Treesitter folding (4.1) keeps.

## 2. Look & feel

### 2.1 Colorscheme

- Catppuccin `mocha`, with auto-integrations so plugins pick up its highlights. Custom highlight overrides cover blink, diagnostic virtual text, diagnostic hint text with its float border and sign, other diagnostic floats, picker chrome, and Supermaven suggestions; the diagnostic ones make the annotated text italic and borderless, reading as annotation, not a box.
- The flavour is named `mocha` rather than left to `auto` with the dark background resolving to `mocha`: the same colours, and a name that does not depend on `'background'`.
- Integrations are the detected set and nothing else: no plugin is named in an `integrations` list, so a plugin's highlights arrive exactly when the plugin is installed. The base configuration works the same way, and its longer list is its larger plugin set — `dap`, `noice`, `telescope`, `which-key`, `cmp`, `treesitter_context`, `flash` and the rest have no counterpart here. Where a plugin is missing nothing is switched on by hand, because an integration for a plugin that is not installed writes groups no window draws.
- The override groups are the base configuration's full set. Beyond the ones above: the cursor-line number in `blue` where the palette has its own colour, the untracked-file sign in `gray`, and the snacks dashboard text, key and terminal, the indent guide and the normal background.
- Two of those overrides name plugins this config does not carry — `NavicText` (nvim-navic) and the three `Sk*` (showkeys) — and one, `ColorTransparent`, is a plugin-local name. Those are set although nothing draws them today, so the palette is the base configuration's the day one of those plugins arrives. `PackageInfoOutdatedVersion` / `PackageInfoUpToDateVersion` are not in that set: `package-info` arrived in 8.2 and draws both on the versions it shows inline in a `package.json` buffer, so the two overrides are live there. `NavicText` carries the foreground only: the background its config renders comes from that integration's `custom_bg` option, not from the override, and there is no navic here to integrate.
- `ColorTransparent` (`#404040`) and `SnacksIndent` (`#313244`) are hex literals in the base configuration and stay literals here, not palette names.
- The compiled palette is keyed on the options table, so a change to these overrides rebuilds the cache for all four flavours once, at the next start. The staleness guard in the plugin file is separate and unchanged: it recompiles when a plugin directory is newer than the cache.

### 2.2 Icons

- `mini.icons` is the single icon source, with per-file and per-extension overrides for fonts, dotfiles and test files.
- A separate table in `lua/config/user/icons.lua` is the app-wide icon vocabulary, consumed by lualine, gitsigns, snacks and bufferline.
- `Why:` two sources, one purpose each: `mini.icons` answers "which icon for this file", the user table "which icon for this UI element".

### 2.3 Statusline

- lualine, one global bar (`laststatus` 3), hidden on the starter page. Left: git branch, project root name, diagnostic counts, filetype icon, pretty path.
- Right: recording state, the last normal-mode command as its count and keys (`12j`), `line:column`. Far right: `percent/lines` on a colored block, palette from catppuccin when available.

### 2.4 Bufferline

- Buffers are shown in `bufferline.nvim`, visible even for a single buffer. Tab width 21, modified marker `●`, close icon, truncation markers on both ends.
- Each tab carries a diagnostics indicator; panel buffers get named offsets, so the explorer, undotree and diff view read as sidebars. The three entries are `minifiles`, `undotree` and `DiffviewFiles`. LazyGit gets none: it opens in a float (6.3), and bufferline reads offsets off `winlayout()`, which holds no floating window, so no offset can fire for it — and a `snacks_terminal` entry, the filetype snacks' lazygit float carries, could not tell one snacks terminal from another either. `Why:` an offset that can never render, or that would caption every snacks terminal "Lazygit", is not an offset.
- The bar is coloured from catppuccin's own bufferline theme, not bufferline's derived palette; those groups are written as overrides, so the theme survives the plugin being set up before the colorscheme loads.

### 2.5 Floats and messages

- Messages and the command line are the built-in `ui2`: no plugin wraps or replaces it, which is what keeps it built-in. The config styles `ui2`'s own message float itself — a rounded border over the message text it already renders — rather than installing anything over it.
- The rounding is one setting: `'winborder'` `rounded`, the built-in default border every float inherits. `ui2` opens its cmdline and dialog windows borderless by itself and leaves its `msg` window to `'winborder'`, so message ids route per id: echo, echomsg, lua_print, bufwrite, quickfix, wmsg, undo and shell_ret to the rounded `msg` float; emsg, echoerr, lua_error, rpc_error, shell_cmd, shell_out, shell_err, verbose, list_cmd and progress to the `pager`; confirm, completion, search_cmd, search_count, typed_cmd, wildlist and empty to the command line. `[""]` is a Lua pattern that matches every message id, so it sends anything unnamed to the `msg` float and, being a pattern, it also wins over a kind entry for any message that carries a string id. Heights cap at 30% of `lines` for `msg` and 50% for `pager` and `dialog`, the expanded cmdline at `'messagesopt'` `maxheight` (50), and a message lives 5 s (`'messagesopt'` `timeout`, the only mechanism `ui2` still reads for it).
- Every custom float is rounded — gitsigns preview, blink documentation and menu, the custom LSP hover, diagnostic floats — with LSP documentation taking the rounded border messages get. The custom LSP hover float is separate, not a `ui2` wrapper: capped at **12 rows × 77 columns** and focusable (5.7).
- `Why:` a capped hover keeps the cursor context visible instead of covering the buffer.

### 2.6 Indentation and delimiters

- Indent guides come from snacks with a thin `▏`, animation and scope highlight off; rainbow delimiters use a global strategy, a tsx-specific query and a 3-color cycle.

## 3. Navigating

### 3.1 File finding

- `<leader>sf` finds files through fff, in an 85% × 80% window, preview right, prompt at the bottom; the snacks finder on the same key stays off while fff is primary.
- `vim.pack` installs the plugin as a checkout; a `PackChanged` hook downloads the prebuilt library on install and update (cargo builds it only if the download fails), so confirming the pending install is the whole setup.
- The picker's chrome and internal keys follow the base configuration: title `Find Files` and the prompt glyph the icon vocabulary holds (2.2), scores shown, no scrollbar, a preview at 61.25% width with no line numbers and no wrapping, and its own key table for select, split, vsplit and tab, `<C-u>` / `<C-d>` preview scroll, `<Tab>` multi-select, `<C-q>` to quickfix and the `<C-p>` / `<S-Tab>` query and grep-mode toggles.

### 3.2 Grep

- `<leader>st` live-greps through fff, `<leader>sz` greps in fuzzy+plain mode, `<leader>*` greps the word under the cursor; the snacks equivalents are off. `<leader>r` is project-wide search-and-replace through grug-far, pre-filled with the current file extension as filter, in a full-height split on the right.
- Those three fff triggers are mapped in the file finder's plugin file (3.1); this section still owns grug-far's `<leader>r` and turning the snacks equivalents off.
- `Why:` grug-far shows the full result set as editable text, which is what makes a bulk replace reviewable before applying it.

### 3.3 Pickers

- One custom layout derived from telescope: results above, input below, preview right, 85% wide × 80% tall.
- The layout is snacks' picker carrying telescope's shape: the results list over the one-row input in the left box, the preview in the right column, one 85% wide × 80% tall float for every picker of the inventory below, and it scales with the terminal instead of clamping: the float is 85% of the columns, never a fixed minimum, at 200, 120, 100 and 80 columns alike.
- The chrome is the reference config's (0.4), taken as it stands: `solid` borders where 2.5's `'winborder'` would round the corners, titles centered on list, input and preview with the input carrying `{title}` alone, the preview at 61.25% of the width — the fraction 3.1 gives the file finder's preview — the prompt glyph 2.2 holds, no numbers or sign column in the preview, `<C-n>` / `<C-p>` walking input history while `<C-u>` / `<C-d>` scroll the preview and `<Tab>` / `<S-Tab>` walk the reversed list, and matches ranked by frecency.
- Inventory: help, highlights, man pages, recent files, registers, keymaps, commands, colorschemes, `.env*` files, other files in the same directory, the file explorer, notes in the Obsidian folder.
- LSP-aware: buffer diagnostics, workspace diagnostics, document symbols, workspace symbols, quickfix list.

| Keys | Action |
| --- | --- |
| `<leader>sh` | help |
| `<leader>sH` | highlights |
| `<leader>sM` | man pages |
| `<leader>sk` | keymaps |
| `<leader>sC` | commands |
| `<leader>sc` | command history |
| `<leader>s"` | registers |
| `<leader>sd` | workspace diagnostics |
| `<leader>sD` | buffer diagnostics |
| `<leader>ss` | document symbols |
| `<leader>sS` | workspace symbols |
| `<leader>sq` | quickfix list |
| `<leader>se` | `.env*` files |
| `<leader>sF` | the secondary snacks explorer (3.4) |
| `<leader>fr` | recent files |
| `<leader>uC` | colorschemes |
| `<leader>s.` | other files in the current file's directory |
| `<leader>sn` | notes in the Obsidian vault |

- `<leader>sf` / `<leader>st` / `<leader>sz` / `<leader>*` are the file finder's (3.1, 3.2), `<leader>r` is grug-far's (3.2) and `<leader>bf` the buffer picker's (1.4); they are not part of this surface.
- Three of those rows reach sources of this step's own: `<leader>se` lists the `.env*` files anywhere under the project root, `<leader>s.` the files beside the current one without recursing, `<leader>sn` the markdown notes under the vault of 1.5. `<leader>se` and `<leader>sF` are the keys the base config already carries for the `.env` picker and the file explorer.
- `<leader>sF` is the file explorer's own key: the snacks explorer of 3.4 opens there, and it is the one row above that keeps its source's own narrow sidebar layout instead of this surface's float.
- An empty result set still opens the picker: a project with no `.env*` file shows an empty list under its title rather than nothing at all.
- The reference config's other picker keys are not adopted: each one either repeats a row above under a different letter or belongs to another step's surface (3.4, 3.5, 6.3).
- `Why:` one picker surface with one layout beats one layout per plugin.

### 3.4 File explorer

- `mini.files` opens with `<leader>-` from the current file; navigation is `L` / `H` / `-` / `<CR>`, and the buffer syncs with `<leader>w`. It is primary: a snacks explorer also exists and stays secondary unless a step says otherwise.
- The four navigation keys are the module's own `go_in`, `go_out`, `go_out_plus` and `go_in_plus` mappings, read as go in, go out, go out and drop the branch to the right, and go in and close the explorer on a file. `<leader>w` takes the place of the module's `synchronize` key instead of standing beside it: one key per action, and buffer-local, so the global force-write of 1.3 keeps its meaning in every other buffer.
- A preview pane sits beside the focused window, 30 columns focused and 80 for the preview, and `=` is the module's `reset`, which goes back to the anchor directory with its first entry focused.
- `<leader>-` anchors the explorer on the current file rather than on the cwd: it opens in that file's directory with the file revealed, and falls back to the cwd only for an unnamed buffer.
- Renames are handled by mini.files' own LSP hooks — `will{Rename,Create,Delete}Files` before the file system action, `did*` after it — which is what updates imports and rewrites the files that point at the old name. There is no snacks rename hook: a second notifier would apply the same workspace edit twice.
- `Why:` the LSP rename path is the whole value of an in-editor explorer for a TypeScript codebase.
- Known exception, recorded not silenced: mini.files clears Neovim's default-explorer autocommand groups (`FileExplorer`, `nvim.dir`) and they do not exist yet when this config runs, so `silent!` hides the message while `v:errmsg` keeps `E216: No such group or event: nvim.dir *`. It changes no behaviour; 9.1 creates those two groups empty before `setup`, which is what removes the message.

### 3.5 Marks and history

- Harpoon: add with `<leader>ha`, menu with `<leader>hm`, jump to slots 1–4 with `<leader>hq` / `hw` / `he` / `hr`; it also carries daily-note shortcuts `<leader>hs` yesterday, `<leader>hd` today, `<leader>hf` tomorrow.
- Undo history is `<leader>u` via undotree.
- The marks plugin is `ThePrimeagen/harpoon` on its `harpoon2` branch, keeping the reference config's per-project list settings. It loads `plenary.nvim` as its dependency, so plenary is installed in the plugin's own `vim.pack` call: a library rather than a topic of its own (1.1), and nothing else in this config uses it.
- The three daily-note keys call `:DailyNote` with the offsets of 1.5 — `-1`, empty, `1` — so the vault path, the template and the file name stay in that one command instead of being repeated on a key.
- Undo history is a plugin window beside the buffer, not a row of the picker surface (3.3): undotree runs with its own defaults, so no picker key is spent on it.

### 3.6 Word jumps

- `]]` and `[[` jump to the next and previous occurrence of the word under the cursor — the article's keys, confirmed in that step.
- Both match the word whole, so `foo` never reaches `foobar`, and both stop at the ends of the buffer instead of wrapping, as the built-in section motions they supersede do.
- A count reaches that occurrence (`3]]` is the third); normal and visual mode are mapped, so a selection extends from one occurrence to the next, while operator-pending mode is not, so `d]]` / `y]]` keep the built-in section motion. No word under the cursor, or no other occurrence, moves nothing.

## 4. Syntax

### 4.1 Treesitter

- nvim-treesitter tracks the `main` branch; highlighting, indent and folding are all enabled, defined by this config itself. Folds come from Treesitter via `foldmethod=expr` and a foldexpr, with customized glyphs, and start open: `foldlevel` and `foldlevelstart` are 99, so no fold is closed on the window at hand or on the ones opened later.
- Parsers install on demand: a `FileType` autocmd starts highlighting and Treesitter indent when a parser exists. The installed set is decided at runtime; read it with `:checkhealth nvim-treesitter`, never from this document.
- The install command is the plugin's own `:TSInstall {language}`; nothing installs a parser at startup, so a language no step has opened yet costs one command, and `:TSUpdate` brings installed parsers to the revisions this plugin revision pins.
- The API decisions, which the `main` branch does not share with `master`: highlighting starts with Neovim's `vim.treesitter.start(bufnr, lang)`, indent is the plugin's `v:lua.require'nvim-treesitter'.indentexpr()` assigned to the buffer's `indentexpr`, and folds are Neovim's `v:lua.vim.treesitter.foldexpr()` assigned to `foldexpr` beside `foldmethod` `expr`, drawing the 1.2 fillchars. The `FileType` autocmd calls `vim.treesitter.language.add(lang)` first and returns when it finds no parser, which is the availability check. The plugin's `setup()` is not called: its defaults already install into `stdpath('data')/site`, which is on `runtimepath`.
- `Why:` install parsers on demand; a fixed parser list is a startup and disk cost with no benefit for languages never opened.

### 4.2 Injections

- One local query extension adds GraphQL highlighting inside ECMAScript template strings for a `/* gql */` marker; it is `; extends`-scoped, so upstream queries survive. The `#graphql` prefix is already covered by the shipped `ecma` injections, so the extension does not duplicate it.

### 4.3 Colors and todos

- `nvim-highlight-colors` paints hex, short hex, rgb, hsl, CSS variables, named colors and Tailwind classes as background.
- TODO/FIXME highlighting exists with its keymaps disabled.
- The colour plugin's `render` is `background`, and each form is switched on by its own option — `enable_hex`, `enable_short_hex`, `enable_rgb`, `enable_hsl`, `enable_var_usage`, `enable_named_colors`, `enable_tailwind`; Tailwind is the one the plugin leaves off by default.
- The todo highlighter is `folke/todo-comments.nvim`, the base config's plugin. At the recorded revision it maps no key itself: the `]t` / `[t` jumps in its README are `vim.keymap.set` examples and the base config's `<leader>xt`, `<leader>xT`, `<leader>st`, `<leader>sT` come from its plugin manager's key list, so its `setup` is called with no such list and the keymaps stay disabled. There is no `keys` setup option to set.

### 4.4 Markdown authoring

- `render-markdown` renders markdown and codecompanion buffers in place. Bullet continuation and renumbering for markdown, text and gitcommit.
- The renderer is `MeanderingProgrammer/render-markdown.nvim`; the second filetype is its own `file_types` option, set to `markdown` and `codecompanion`. codecompanion itself is installed by no step, so that entry is inert until a buffer of the filetype exists — the plugin registers the filetype and nothing else about codecompanion is configured here.
- The look is the base config's, which gets it from LazyVim's markdown extra; the four groups where that differs from the plugin's own defaults are written out, since otherwise a rebuild takes the defaults and renders differently: `heading` with `sign = false` and `icons = {}`, `code` with `sign = false`, `width = "block"` and `right_pad = 1`, and `checkbox.enabled = false`, so a task list shows its literal `[ ]` / `[x]` instead of icons. Everything else is the plugin's default because both configs already agree on it: the `sign` block stays enabled, bullets stay `● ○ ◆ ◇`, code keeps its `󰢱 lua` language badge, and pipe tables keep their border.
- The bullet plugin is `bullets-vim/bullets.vim`, the base config's plugin, and it owns both halves: its `<CR>` mapping continues the item and `bullets_renumber_on_change` is on, so an insertion in the middle of an ordered list renumbers the items after it. Its filetypes are `markdown`, `text` and `gitcommit`, listed in `bullets_enabled_file_types` rather than left to the plugin's default.

### 4.5 Structural editing

- `mini.surround` with `sa` / `sd` / `sr` / `sf` / `sF` / `sh`; `mini.pairs` and `mini.ai` with their defaults.
- `treesj` splits and joins nodes with `<space>j`; `template-string` converts between quotes and template strings in TS/JS files.
- Those six surround keys are `mini.surround`'s own defaults, so its `setup` overrides no `mappings`; the same defaults also bring the `sfl` / `sFn` search variants and `cover` search, which finds only a surrounding the cursor already sits inside. `mini.pairs` and `mini.ai` take their defaults as well, no option overridden for a key name; `mini.ai`'s mapping set is what replaces Neovim's own `an` / `in` incremental selection.
- The splitter is `Wansmer/treesj` on its `toggle` — split when joined, join when split — with the plugin's own default keys off so `<space>j` (literally `<Space>j`, the leader being a space, 1.2) is the only one. The converter is `axelvc/template-string.nvim` in `typescript`, `javascript`, `typescriptreact` and `javascriptreact`; it maps no key and needs none, converting while typing, and `remove_template_string` is on so backticks with no interpolation left turn back into quotes — the plugin's default single ones.
- `Why:` these are the edits an agent's diff most often needs fixed by hand: a wrapped argument, a stray pair, a joined object literal.

## 5. Code smarts

### 5.1 Language servers

- One tool installer, `WhoIsSethDaniel/mason-tool-installer.nvim`, owns installation for every tool this spec names — servers here, formatters (5.5) and linters (5.6) — through one Mason-package `ensure_installed` list. No auto-update: a tool moves only when a step moves it. Starting a server stays `vim.lsp.enable`'s job, never the installer's.
- **Fourteen languages, each with a working server:** astro, docker, git, go, json, lua, markdown, rust, sql, svelte, tailwind, toml, typescript (with `tsc`, the official TypeScript 7 server), yaml. Which server serves which language is the implementation's choice unless this spec names one.
- Named: typescript is `tsc` and markdown is `markdown-oxide`.
- **Beyond the languages:** the `black` Python formatter, prettier (5.5), ESLint linting (5.6), and Supermaven completion (7.1). Every attached server is told the client supports file renames.
- `Why:` `tsc` is the official TypeScript implementation, and the only server that tracks it: TypeScript 7 is the Go-native compiler, which speaks LSP itself (`tsc --lsp`), so the server is the compiler instead of a second program re-implementing its features against a bundled SDK. One server per buffer, as before: a second TypeScript server on one buffer duplicates every diagnostic.
- The Mason half is `mason-org/mason.nvim`, its bridge to the built-in client is `mason-org/mason-lspconfig.nvim`, and `neovim/nvim-lspconfig` supplies the per-server `lsp/<name>.lua` configs. The bridge translates a server name to its Mason package and calls `vim.lsp.enable` for every installed server, so no server gets an `lspconfig.setup` call and nothing else enables one; installing them belongs to the tool installer above. `vim.lsp.enable` is only ever handed a language server: nvim-lspconfig also ships `lsp/stylua.lua` and `lsp/oxfmt.lua` for two of the formatters the shared list installs, and enabling those would attach a second, formatting client to the buffers 5.5 and 5.6 own, so they stay out of the enable list. `lsp/oxlint.lua` is not one of those exceptions: the oxc project's own editor setup is that server (`oxlint --lsp`), and it is what 5.6's JavaScript-family linting runs on, so it is enabled.
- The list is checked on every start, headless included. `--headless +qa` quits before that check runs, so a first headless start installs the plugins and no tool; a headless run that stays alive installs the same list an interactive one does.
- One server per language, by server name (Mason package in brackets):

| Language | Server | Why this one |
| --- | --- | --- |
| astro | `astro` [astro-language-server] | the language's own server; no other claims `.astro` |
| docker | `dockerls` [dockerfile-language-server] | serves Dockerfiles; compose files are YAML and belong to `yamlls` |
| git | `harper_ls` [harper-ls] | no Mason server names git's filetypes; this is the one LSP that claims `gitcommit` and also ships as a single binary |
| go | `gopls` [gopls] | the official Go server |
| json | `jsonls` [json-lsp] | the vscode JSON server, schema-aware |
| lua | `lua_ls` [lua-language-server] | the config's own language |
| markdown | `markdown_oxide` [markdown-oxide] | named by this step |
| rust | `rust_analyzer` [rust-analyzer] | the official Rust server |
| sql | `sqls` [sqls] | a language server rather than a formatter; it is the only SQL LSP in the registry |
| svelte | `svelte` [svelte-language-server] | the language's own server |
| tailwind | `tailwindcss` [tailwindcss-language-server] | the language's own server |
| toml | `taplo` [taplo] | the language's own server |
| typescript | `tsc` [tsc] | named by this step: the official TypeScript 7 server, run as `tsc --lsp`; the same package is the compiler 5.6 runs |
| yaml | `yamlls` [yaml-language-server] | schema-aware, and the compose/YAML dialects hang off it |

- `harper_ls` keeps only `gitcommit`, `gitrebase` and `gitconfig` as its filetypes: its shipped list is every language here, so left alone it would be a second server on each of the other thirteen. Its settings are not this step's (5.3).
- `tsc` serves both roles from one package: 5.1's TypeScript server and the compiler binary 5.6 runs. It is the only TypeScript language server the list installs. Which binary it starts is nvim-lspconfig's decision, per project: a workspace `node_modules/.bin/tsc` wins only when it reports `--version` 7 or newer, because only the native compiler speaks `--lsp`, so an older local TypeScript is skipped in favour of the one on `$PATH` — Mason's 7.0.2 — and with no qualifying binary the server does not attach at all, saying so: `tsc: no binary supporting --lsp found (requires TypeScript 7.0+)`.
- The rename capability is one global entry, `workspace.fileOperations.willRename` in `vim.lsp.config('*')`'s `capabilities`. It is the boolean `true`, not the `{ filters = … }` object LSP documents for the field: taplo deserializes it as a boolean and refuses to initialize with `InvalidParams` when it is a table.

### 5.2 Diagnostics

- Underline plus virtual text, severity sorted, `update_in_insert` **on** (live feedback while typing), focusable rounded float, message code appended.
- Gutter signs plus `numhl`, so the line number is colored by the worst diagnostic on it.
- `<leader>lj` / `<leader>lk` jump with a float; `<leader>lq` sends buffer diagnostics to quickfix.
- The configuration is one `vim.diagnostic.config` call in `lua/plugins/diagnostics.lua`: `underline`, `virtual_text`, `severity_sort` and `update_in_insert` `true`, `signs.numhl` mapping every severity to its `DiagnosticSignError`/`Warn`/`Info`/`Hint` group, and `float.focusable` `true`; the sign letters stay the default `E`/`W`/`I`/`H`. `border` is left unset because `'winborder'` `rounded` is the single rounding every float inherits (2.5), and the message code is the float's own `suffix` default, printing `error message [E1]` — a `format` appending the code too would print it twice.
- `numhl` is a field of the same `signs` table that draws the sign, not an alternative to it: one sign extmark per diagnostic carries both `sign_text` and `number_hl_group`, so a diagnostic gets its gutter sign and its coloured line number together, and `severity_sort` raises the worse severity's sign priority, so a shared line takes the worst one's letter and colour.
- `Why:` `numhl` keeps the diagnostic gutter readable without widening the sign column.

### 5.3 Per-server settings

- Every server's settings live in `after/lsp/<name>.lua`, one server per file — built in on this Neovim (`Verify:` `:help vim.lsp.enable`); move one server at a time and re-check after each.
- `tsc`: the official TypeScript 7 server. Extra keys: `gD` source definition and `<leader>lo` organize imports; `gR` file references and `<leader>lv` pick the TS version are deliberately unmapped, because this server has no such feature to bind (below).
- `cssls` ignores unknown at-rules in css/less/scss and supports single files; `markdown_oxide` gets the completion client's LSP capabilities plus dynamic watched-file registration, so it can create unresolved notes.
- Inlay hints are on globally and toggleable with `<leader>th`; code lenses off globally, with the markdown exception in 1.5.
- `lua_ls` is told this Neovim's Lua is LuaJIT, and gets two libraries: Neovim's own `---@meta` annotations under `$VIMRUNTIME/lua`, and this config's `types/` stub directory — both built at runtime from `vim.env.VIMRUNTIME` and `vim.fn.stdpath("config")`, so they follow a mise upgrade and the checkout instead of a hardcoded path. Rex ships no Lua definitions, so `types/rex.lua` is a hand-written stub of its published API: `rex` becomes a typed global with signatures, and `diagnostics.globals` stays empty, so a misspelled member is flagged rather than silenced. `runtime.version` is client-wide — one LuaJIT value covers this config and the Lua 5.1 Rex runs; a workspace needing true 5.1 strictness carries its own `.luarc.json`.
- The setting names a rebuild would otherwise guess, and on this server they are few. Its settings are the `js/ts` options nvim-lspconfig ships: the six `js/ts.inlayHints.*` kind switches plus `suppressWhenArgumentMatchesName`, `referencesCodeLens` and `implementationsCodeLens`. Nothing is added on top, because the four settings the previous TypeScript server took have no counterpart here, each checked against the 7.0.2 binary: no `autoUseWorkspaceTsdk` and no `tsdk` string at all (the server is the compiler; there is no SDK path to point at), no `enableMoveToFileCodeAction` (its `codeActionProvider.codeActionKinds` lists only `quickfix`, `source.organizeImports`, `source.removeUnusedImports`, `source.sortImports` and `source.fixAll`), no `maxInlayHintLength` (no such option name, and no `maximumLength` either), and no `enableServerSideFuzzyMatch`. The hints themselves do arrive: with lspconfig's `js/ts.inlayHints` settings the server answers `textDocument/inlayHint`, and every hint kind is off until one is switched on, so what 5.3 keeps is that the kinds are on. The 30-character cap is dropped, not emulated: measured, a 64-character hint (`: { aLongPropertyName: string; anotherLongPropertyName: number }`) came back whole, and there is no length setting to shorten it.
- Two of the four keys live in that server's own `on_attach`, buffer-local, not in `lua/plugins/lsp.lua`: each one asks this client for something, so on a buffer without it a global map would be dead. `gD` is `custom/textDocument/sourceDefinition`, the server's own source-definition entry point — the request behind the `experimental.customSourceDefinitionProvider` capability it advertises in its `initialize` result — and it takes the same `TextDocumentPositionParams` as `textDocument/definition` (`vim.lsp.util.make_position_params`) and answers the same `Location[]` / `LocationLink[]`, so it reads like the plain definition and differs only where a re-export sits in between. `<leader>lo` is the `source.organizeImports` code action, requested by kind (`context.only`) and applied by Neovim, which is the honest equivalent of the old server's `typescript.organizeImports` command: this server's `initialize` result has no `executeCommandProvider` at all, so each of the four `typescript.*` commands answers `-32600 InvalidRequest`, measured for all four. The other two are left unmapped rather than redirected: `gR` file references has no counterpart — `typescript.findAllFileReferences` does not exist here, the binary carries no `fileReferences` feature, and no capability returns references for a file rather than a symbol, so the only near-miss would be `gr`'s symbol references under a second key — and `<leader>lv` has no version to pick from, since the compiler the server runs is the binary that was started, and picking a different one is the same per-project binary selection 5.1 describes.
- `cssls` takes one `lint` table per dialect, so ignoring unknown at-rules is written three times: `css.lint.unknownAtRules`, `less.lint.unknownAtRules` and `scss.lint.unknownAtRules`, each `ignore`. Single files need no entry: Neovim's own `workspace_required` already defaults to `false`, which is what lets a lone `.css` attach with no project root. No file in this config installs a CSS server — 5.1's list names none — so `cssls` stays unenabled until a step adds one to that list.
- `markdown_oxide` adds exactly one capability, `workspace.didChangeWatchedFiles.dynamicRegistration = true`: with it the server registers a `**/*.md` watcher of its own, and that is what lets it create a note for a link that points at nothing (its code action on an unresolved `[[link]]` is `Create File: "<name>.md"`, a `create` entry a client applies like any other workspace edit). The completion capabilities 5.4's blink supplies are not repeated in that file: blink registers them on the `'*'` config, and the `'*'` merge puts them under every server's resolved config before `after/lsp/` is layered on.
- Inlay hints are one global switch, `vim.lsp.inlay_hint.enable(true)` with no buffer filter, which is the marker a client attaching later reads as well; `<leader>th` is the documented toggle, `vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled())`, so a second press turns them back on rather than only off.
- Code lenses are off globally through the per-buffer switch Neovim leaves off, which is why no codelens line exists in `lua/plugins/lsp.lua` and why 1.5's autocmd works: `codelens.is_enabled()` reads `false` for every buffer, and the autocmd's `codelens.enable(true, { bufnr })` is the one call that flips a buffer on. The two levers that look like they belong there are both wrong, measured: a global `vim.lsp.codelens.enable(false)` is an AND-gate over that per-buffer switch rather than a default, so it also leaves the markdown buffer 1.5 enabled reading `false`; and `textDocument.codeLens = false` is not a valid LSP shape — `markdown_oxide` answers `InvalidParams: invalid type: boolean `false`, expected struct DynamicRegistrationClientCapabilities` and refuses to initialize — so `vim.lsp.config('*')` carries no codelens capability either. A client that does not advertise lenses gets none, which is what 1.5's `server_capabilities.codeLensProvider` check is for.

### 5.4 Completion

- blink.cmp. Release tags are allowed, but each still resolves to a single recorded revision (1.1). This step pins a branch instead: `main`, blink's 2.0 development line, the only line whose command-line ghost text reaches the built-in command line (2.5). A rebuild resolves that pin to whatever `main` is at the time; 1.1's one-revision rule tolerates that moving target only because the lockfile records the revision the tree was built at.
- Enter accepts, `<C-space>` shows documentation, `<C-j>` / `<C-k>` move the selection, Tab / S-Tab walk snippets first. The menu is rounded, with Treesitter highlighting and codicon kind icons; documentation opens with no delay.
- Command-line completion is on with ghost text, and `<C-j>` / `<C-k>` cycle entries there.
- `preselect = false` and `auto_insert = true`: no item preselected, the first match inserted automatically.
- The plugin is `Saghen/blink.cmp` at the branch `main`, with `Saghen/blink.lib` at `main` beside it: 2.0 split the plugin in two, blink.lib carrying the shared config and native runtime and blink.cmp the engine, and blink.cmp does not load without it (`loop or previous error loading module 'blink.cmp'`). For each, the lockfile records the revision this tree was built at: `0161669` and `e53ebc7`.
- The decisions a rebuild would otherwise guess, at those revisions, where 2.0 keeps the option names `v1.10.2` had: the selection is `completion.list.selection.preselect` / `.auto_insert`; the documentation window is `completion.documentation.auto_show` with `auto_show_delay_ms = 0`; the menu labels take Treesitter highlighting through `completion.menu.draw.treesitter = { "lsp" }`; neither window sets a `border`, so both inherit `'winborder'` `rounded` (2.5), like every other float in this config.
- The kind icons are `appearance.kind_icons`, read from the `kind` table of `lua/config/user/icons.lua` (2.2) — that is the codicon set. The plugin's own default is a Material Design Icons set, and the reference config's source, `lspkind`'s codicons preset, is installed by no step.
- The insert-mode key table, with `keymap.preset = "none"` so no preset key arrives beside these: `<CR>` `accept`, `<C-space>` `show` then `show_documentation` / `hide_documentation`, `<C-j>` / `<C-k>` `select_next` / `select_prev`, `<Tab>` / `<S-Tab>` `snippet_forward` / `snippet_backward` first and `select_next` / `select_prev` after them, every one ending in `fallback` so an unhandled key keeps its built-in meaning. Those six are the plugin's own buffer-local insert-mode maps, applied on `InsertEnter`; none is a global map and none is written by this config.
- The command line is `cmdline.enabled` with `cmdline.completion.ghost_text.enabled` on, and `cmdline.keymap.preset = "none"` carrying `<C-j>` `show` then `select_next` and `<C-k>` `show` then `select_prev`. Documentation opens with no delay because selection triggers it: with nothing preselected, `<C-space>` has no item to describe until `<C-j>` / `<C-k>` or a completed item selects one, and thereafter it toggles the window.
- The ghost text is delivered, which is what the pin buys: 2.0 draws it into `vim._core.ui2`'s command-line buffer, so typing `:e ` plus a fragment renders the rest of the first match on the built-in command line before any key is pressed — a pty run of `:e zz` painted the row `:e zzalpha.txt` with no menu open, blink's cmdline ghost-text state open and `zzalpha.txt` its selected item, where the same run at `v1.10.2` painted `:e zz` with that state closed. `<C-j>` / `<C-k>` keep working on top of it: each opens the menu, and cycling moves the selection into the command line past that ghost text.
- 2.0's Rust fuzzy matcher is a separate build, not something `vim.pack` produces: this tree has none, so startup prints blink's two warnings ("Rust fuzzy matcher not available, falling back to Lua implementation.") and the Lua matcher runs. Building the matcher where one is wanted is `:BlinkCmp build`, and it leaves the pinned revisions as the lockfile records them.
- `Why:` `preselect = false` with `auto_insert = true` means typing never gets stuck on an unwanted first candidate.

### 5.5 Formatting

- Format-on-save is **off**; `<leader>lf` formats the buffer on demand, forced without a matching formatter.
- conform formats JS/TS/JSX/TSX/markdown with `oxfmt` first; prettier runs only as the project-level fallback, when the project configures it. `black` is enabled for Python.
- The shared list (5.1) installs those formatters plus `stylua`, which formats the config's own Lua (1.1); it deliberately skips `rustfmt`, because rustup owns it.
- The decisions a rebuild would otherwise guess: the runner is `conform.nvim`, set up with one `formatters_by_ft` chain and no save hook at all — no `format_on_save`, no `format_after_save`, no `BufWritePre` autocmd; the chain is `javascript`, `javascriptreact`, `markdown`, `typescript` and `typescriptreact` on `oxfmt` then `prettier`, `python` on `black`, `lua` on `stylua`, each list running its first *available* entry (`stop_after_first = true`), with `lsp_format = "never"` so `rust_analyzer` — the server that would run `rustfmt` — is never the formatter. Rust has no chain entry at all, which is what makes `rustfmt` unreachable however it is installed.
- "Forced without a matching formatter" is not a `force` option: conform has none. It is the `_` filetype entry — `trim_whitespace`, conform's own Lua formatter, needing no executable and no project — which conform consults after every real filetype lookup misses, so `<leader>lf` formats something on any buffer and never reports `Formatters unavailable`.
- "When the project configures it" is `require_cwd = true` on `prettier`: prettier's own `cwd` walks up from the file for a prettier config file (`.prettierrc*`, `prettier.config.*`) or a `package.json` carrying a `prettier` key, and `require_cwd` turns "found no such root" into "unavailable" — outside such a project prettier is skipped rather than run with its defaults.
- `black` carries a 5 s timeout: its first run in a session compiles its bytecode and measured 0.99 s against conform's 1000 ms default, which would hand the buffer back unformatted with `Formatter 'black' timeout`.

### 5.6 Linting and type checking

- `nvim-lint` runs `eslint_d` for the JavaScript family — `javascript`, `javascriptreact`, `typescript`, `typescriptreact` — only where the project has an ESLint configuration of its own, and runs no oxlint itself; markdown runs markdownlint with `MD013` disabled.
- `tsc.nvim` runs a project type check on `<leader>lt`.
- `Why:` a full `tsc` pass catches what per-file diagnostics cannot: cross-module type regressions.
- The decisions a rebuild would otherwise guess. The runner is `nvim-lint` at `6bf29b9`. The linter it runs for markdown is its builtin `markdownlint`, which is the `markdownlint` binary 5.1's list installs (npm markdownlint-cli), not the list's other Markdown linter `markdownlint-cli2`: cli2 takes its rules only from a configuration file and has no switch to turn one off, while markdownlint-cli's `--disable <rules…>` does it from the command line and overrides a project's own configuration file. A command line reaches a linter here the only way this runner has — the linter table's own `args` field — so the config sets `args = { "--stdin", "--disable", "MD013" }`. Measured on a buffer whose third line is 199 characters: with those args the only diagnostic is `MD019/no-multiple-space-atx` on line 1, and with the linter's default `{ "--stdin" }` the same buffer also reports `MD013/line-length [Expected: 80; Actual: 199]`.
- oxlint is Mason's `oxlint` package (npm `oxlint` 1.95.0), and it reaches the JavaScript family as a server, not as a linter of the runner above: nvim-lspconfig's `lsp/oxlint.lua` starts `oxlint --lsp`, the oxc project's own editor setup — their editor documentation recommends that binary from the project, and nvim-lspconfig adopted it as a recommended server. It is also the only path that carries oxlint's `oxc.fixAll` / `source.fixAll.oxc` code action and lints what the buffer holds before a save, because the server syncs the buffer in memory instead of reading the written file. Its rules are the `correctness` category oxlint enables by default: on a scratch `a.js` holding `const unused = 1;` and `if (a == b) {}`, with no configuration anywhere, the buffer held one `eslint(no-unused-vars)` from `source oxc` and nothing on the `==` line.
- A rule outside that default set is the project's own fact, and for the server it is a configuration file rather than a command-line flag: the same scratch file with an `.oxlintrc.json` carrying `{ "rules": { "eqeqeq": "error" } }` reported `eslint(eqeqeq): Expected === and instead saw ==` at 2:7, again from `source oxc`. This config adds no such file and no such rule, so `eqeqeq` — which the ESLint-only arrangement this step replaced reported as an error — arrives only where the project asks for it.
- The server is what covers TypeScript and JSX: `lsp/oxlint.lua` declares the four JavaScript-family filetypes this step names plus `vue`, `svelte` and `astro`, and oxlint carries its own parser, so all of them are linted with no project install — precisely what the ESLint-only arrangement could not do, because ESLint with no configuration matches only `.js`, `.mjs` and `.cjs` and answered `File ignored because no matching configuration was supplied` for a `.ts` buffer. Measured under an `.oxlintrc.json`: an `a.ts` holding the same two lines reported `eslint(no-unused-vars)` at 1:7 and `eslint(eqeqeq)` at 2:7 from `source oxc`.
- Which linter runs is a per-buffer fact read from the buffer's path before any linter starts: `eslint_d` only where the project configures ESLint itself, and no linter of this runner otherwise, where the server already reports the buffer. The markers are the ones ESLint reads — `eslint.config.js`, `eslint.config.mjs`, `eslint.config.cjs`, `eslint.config.ts`, `.eslintrc`, `.eslintrc.js`, `.eslintrc.cjs`, `.eslintrc.json`, `.eslintrc.yml`, `.eslintrc.yaml`, and an `eslintConfig` key in `package.json` — looked for in the buffer's directory first and then in every directory above it up to the filesystem root, which is how far ESLint's own lookup walks: flat configuration has no `root` flag that would stop the search at a repository root. That walk is one helper in `lua/config/lsp.lua` (1.1), `project_configures_eslint(bufnr)`, which the runner's filter asks; no second copy of the markers or the walk exists. Measured: an `eslint.config.js` two directories above the buffer keeps `eslint_d` running and its rule appears in the diagnostics; the same file with no marker anywhere above it gets nothing from this runner at all.
- The gate is `try_lint`'s `filter`, because this revision of the runner (`6bf29b9`) has no per-linter `condition` field. A linter table carries `cmd`, `args`, `stdin`, `append_fname`, `stream`, `ignore_exitcode`, `env`, `cwd` and `parser` (`lint.Linter` in `lua/lint.lua`), and `filter` is a function called once per linter that keeps it when it returns true — that is the whole extension point. `eslint_d` is therefore named under each JavaScript-family filetype and dropped per buffer where the marker walk finds nothing.
- ESLint's command line carries no rules of its own any more: `--no-config-lookup` and `--rule` are gone, because the linter now runs only where the project has a configuration and that configuration's rules are the reason to run it. Measured in a project whose `eslint.config.js` turns `eqeqeq` off and `no-empty` on: a save of its `a.js` reports `no-empty` from `eslint_d` and no `eqeqeq` from it — the runner never runs oxlint, so it adds no rule of its own; the server's separate output is the overlap recorded below.
- The ESLint that `eslint_d` 15.1.1 carries is 10.16.0, and it reads flat configuration only. A project whose sole marker is a legacy one — `.eslintrc.json` or a `package.json#eslintConfig` key — still keeps `eslint_d`, which answers `Error: Could not find config file.`, and that output is swallowed by the linter's own parser as it always was, so such a project is left with the server's diagnostics only. Both markers were measured.
- ESLint's executable stays Mason's `eslint_d` package (npm `eslint_d` 15.1.1, carrying the ESLint CLI it wraps — 10.16.0 in this tree). Mason has no `eslint` package at all, and its other ESLint entry, `eslint-lsp`, is a language server rather than the CLI this runner spawns, so `eslint_d` is the only one that puts an ESLint on the machine. The `--stdin-filename` handed to ESLint is the buffer's name resolved through `vim.uv.fs_realpath`: ESLint drops a file outside its base path with `File ignored because outside of base path`, and when the working directory is reached through a symlink — macOS' `/var` temp directory is one — the unresolved buffer name and ESLint's resolved base path disagree and the file is dropped. `--no-warn-ignored` closes the neighbouring case: which files ESLint's flat configuration covers is the configuration's own fact, so a `.ts` or `.tsx` buffer in a project whose config matches only JavaScript is ignored, and the run answers `File ignored because no matching configuration was supplied.` as a warning that arrives as an `eslint_d` diagnostic on every save. Measured on such a buffer: without the flag one `eslint_d` diagnostic, with it none.
- The trigger is one autocmd, `BufWritePost` in an augroup named `Lint` (1.5, the fifth group), calling `try_lint(nil, { filter = … })`: this runner is pull-based, so without a trigger nothing lints, and the filter is the per-buffer choice above. No debounce is added because it cancels a linter still running for the buffer instead of queueing a second one.
- `tsc.nvim` at `e083bcf` runs `:TSC` on `<leader>lt`, and the surface is its own quickfix list: title `TSC`, opened when there are errors, never focused, and copied into no diagnostics, so 5.2's servers stay the only source of per-line messages; progress and the summary are the plugin's notifications. The command line is its default `tsc --noEmit --project <nearest tsconfig>` with `pretty_errors` on, which is why the quickfix text reads `TS2322: I was expecting a type matching 'number', but instead you passed 'string'.` for the compiler's own `a.ts(2,14): error TS2322: Type 'string' is not assignable to type 'number'.` Watch mode and `auto_start_watch_mode` are off: the key is the only run, not every save and not every TypeScript buffer entered.
- The binary is the same package 5.1 starts as the server, and that is safe: the plugin resolves `tsc` from the project's `node_modules/.bin` first and `$PATH` second, where Mason's 7.0.2 is, and the server runs that same file as `tsc --lsp --stdio` — two invocations of one compiler with no shared state, and `--noEmit` writes nothing, so the check cannot disturb the client. The one divergence is a project-local `tsc` older than 7, which this check uses and the server skips for lack of `--lsp` support.
- The two paths meet in a project that configures ESLint, because the server attaches on its own root markers and not on this runner's, and **the server is deliberately not gated**. That is a decision with a cost this spec records rather than hides: measured on a scratch `a.js` in a project whose `eslint.config.js` sets `no-unused-vars` and `eqeqeq` to error, the buffer held `no-unused-vars` twice — once as `source oxc` from the server, once as `source eslint_d` from the runner — and `eqeqeq` once, from `eslint_d`. `eslint_d`'s own half of that is the filter working as designed: it ran there, and it did not run in the project with no marker at all.
- The choice behind it is oxlint from the server, made by the person who runs this config: the server is the editor path the oxc project recommends, it carries the `oxc.fixAll` code action and lints unsaved buffers, and it cannot serve an ESLint configuration instead — oxlint reads `.oxlintrc.json` only (`--config=eslint.config.js` fails), so where both exist the two notifiers simply report what each can see. Suppressing the server there is one `root_dir` function away — a `root_dir` function that never calls `on_dir` keeps LSP off a buffer (`:help vim.lsp.config`) — and it is rejected on purpose: oxlint from the server everywhere, with its duplicate diagnostics in an ESLint project, and the human stops the server by hand where that overlap gets in the way. One shared rule arriving twice is therefore the accepted trade, not an owed fix.
- `eslint_d` keeps running in an ESLint-configured project either way, which is the part of the preference that stands: the project's own ESLint rules are the reason the runner keeps a linter for such a project, and the ungated server does not change that — both run, and that is expected.
- Owed: 5.1's list still installs `markdownlint-cli2` although the linter above is `markdownlint`; dropping it is a list change no step has made yet.

### 5.7 LSP keymaps

- `K` is a custom multi-client hover: every attached server is queried, results listed with client names when there is more than one, an open float focused.
- `<leader>la` code action, `<leader>ll` code lens, `<leader>lr` rename; `gd` and its siblings belong to this config's keymap set too — nothing above supplies them — checked with `:verbose map gd`.
- The hover reuses `vim.lsp.buf.hover` instead of writing a second multi-source request: on this build it already sends `textDocument/hover` to every attached client through `vim.lsp.buf_request_all`, drops an answer that carries no contents, writes `# <client name>` before each answer when more than one client replied, separates the answers with `---`, highlights the answered range and opens the result in `markdown` through `vim.lsp.util.open_floating_preview` under the `textDocument/hover` focus id. What it leaves to its caller is only the size, and that is the whole custom hover: with no `width`, `height`, `max_width` or `max_height` the float grows to its widest and tallest answer — measured 118 columns × 22 rows in a 120-column terminal, which is 2.5's cap broken — so `K` passes `max_width` 77, `max_height` 12 and `focusable` `true`, which is the plugin-free float `open_floating_preview` opens, not a `ui2` window. Those two numbers are the window's own cells, the unit `nvim_win_get_config` reports, and `border` is deliberately unset: `'winborder'` `rounded` draws the rounded border (1.2, 2.5) outside them.
- Measured on a symbol whose answer was 186 cells wide and 18 rows tall: the float came back `width` 77, `height` 12, `focusable` true, border `rounded` (`╭╮╰╯`), rows 13–18 left for the scroll, the first rows being the signature block and the doc text. A second `K` focused that same float instead of stacking another — the `textDocument/hover` focus id is what makes `open_floating_preview` focus the window already open — and `CTRL-D` there scrolled the float's top from row 1 to row 4, which is how the rest of a capped hover is reached.
- With one client answering, no client-name heading appears, because the heading is written only when more than one client replied, and one `K` is one request per attached client. This config ships one server per language (5.1), so no buffer of it has two hover-capable clients; the multi-source path was measured with two `lua_ls` clients on one buffer, where the capped float's first row read `# lua_ls` and its 77 × 12 held over 22 answered rows.
- A buffer no hover-capable client serves keeps `K`'s built-in meaning: the map is global, so it falls back to the `'keywordprg'` lookup there, measured by opening `syntax.txt` through `K` with `'keywordprg'` `:help` on a text buffer with zero clients.
- The three leader keys are global, normal mode, and call the same functions Neovim's own global `gra`, `grx` and `grn` call: `<leader>la` `vim.lsp.buf.code_action()`, `<leader>ll` `vim.lsp.codelens.run()`, `<leader>lr` `vim.lsp.buf.rename()`. They are not buffer-local, and that is deliberate: this file may not open an `LspAttach` autocmd (1.5 owns the groups and this step adds none), and `vim.lsp.config('*')`'s `on_attach` is replaced rather than merged by a server that defines its own — measured, `vim.lsp.config['tsc'].on_attach` is tsc's own while `vim.lsp.config['lua_ls'].on_attach` is the `'*'` one — so a map written there would be missing exactly on `tsc` (5.3). Global keeps them beside 5.2's `<leader>lj` / `<leader>lk` / `<leader>lq`, 5.5's `<leader>lf` and 5.6's `<leader>lt`, and beside the built-in `gra` / `grx` / `grn` they overlap.
- Measured: `<leader>la` on an `oxlint` diagnostic offered `Disable eqeqeq for this line` and `Disable eqeqeq for this whole file` and applied the first, inserting `// oxlint-disable-next-line eqeqeq`; `<leader>lr` on a `lua_ls` function definition prompted `New Name: ` and renamed the definition and its call site together; `<leader>ll` on the markdown lens `1 reference` executed it and moved the cursor to the referenced position, where a line without a lens answers `No codelens at current line`. That lens exists in markdown only because 5.3 keeps lenses off everywhere else: the check made 1.5's own `codelens.enable(true, { bufnr })` call, since `CursorHold` is not delivered while a script drives the loop.
- `gd` is the one key of that family this Neovim does not supply — measured, `gd`, `gD` and `gr` come back unmapped — so it is mapped to `vim.lsp.buf.definition()`, and the pattern motion `gd` is built in as stays for a buffer no definition-capable client serves (measured: the cursor walked from the later use to the earlier declaration in a text buffer with zero clients). The rest of the family is left alone, each for its own reason:

| Key | What answers it | Why it is not written here |
| --- | --- | --- |
| `gd` | this config, global | nothing else supplies a definition jump; the built-in motion remains where no client answers |
| `gD` | 5.3, buffer-local in `after/lsp/tsc.lua` | source definition on `tsc` buffers, unmapped elsewhere; a global declaration jump would make one key mean two things |
| `grn`, `gra`, `grr`, `gri`, `grt`, `grx`, `gO` | Neovim's global LSP defaults | rename, code action (also visual), references, implementation, type definition, run the code lens, document symbols — supplied, so not shadowed |
| `gr` | Vim's virtual-replace operator | an LSP map on `gr` would also make the `grn` / `gra` / `grr` / `gri` / `grt` prefix ambiguous |
| `gi`, `gy` | Vim's insert-at-last-change; nothing | `gi` is a real built-in motion, and `gy` would only repeat the type definition `grt` already answers |

- Measured with `maparg` in a Lua buffer (`lua_ls` attached) and a TypeScript buffer (`oxlint` and `tsc` attached): `K`, `<leader>la`, `<leader>ll`, `<leader>lr` and `gd` are all global (`buffer=0`) in both, `gD` reads `buffer=1` and `Go to source definition` in the TypeScript buffer only, and `:verbose map gd` reports `n  gd  * <Lua …: ~/.config/nvim/lua/plugins/lsp.lua:93>  Go to definition`.

## 6. Git

### 6.1 Signs and blame

- Gitsigns' unstaged signs reuse the shared icon vocabulary; word diff is off, untracked files are attached, previews are rounded. Inline blame is **always on**, with author, relative time and summary, and "Not Commited Yet" for uncommitted lines.
- The glyphs come from the vocabulary's `ui` table, one `text` per sign type: `add`, `change`, `changedelete` and `untracked` → `ui.BoldLineLeft` (`▎`), `delete` and `topdelete` → `ui.TriangleShortArrowRight` (``). That is the base configuration's sign table, glyph for glyph: one marker for a line that changed, arrived or is untracked, one arrow for a line that went away, at the top of the file or not. The `git` table's file-state glyphs — `LineAdded`, `LineModified`, `LineRemoved`, `FileUntracked` — are no longer what the sign column draws.
- Gitsigns draws unstaged hunks from one `signs` table and staged ones from a second, `signs_staged`, which stays at the plugin's own default — `┃` for a change and for an addition, `▁` for a deletion, `▔` for a deletion at the top of the file, `~` for a change that also drops lines. The vocabulary governs unstaged signs only, so a staged hunk draws the plugin's glyph: a staged top-of-file deletion is `▔` under `GitSignsStagedTopdelete`, where its unstaged form is the vocabulary's arrow under `GitSignsTopdelete`. That is what the base configuration does too: it sets no `signs_staged` either, so its staged hunks keep the plugin's glyphs, and only its unstaged table is its own.
- Word diff is written `false` rather than left to the default: this Neovim's `'diffopt'` contains `internal`, which is all word diff would need to switch on.
- The preview needs no `border` of its own. `preview_config` reaches `nvim_open_win` without one, so the float inherits `'winborder'` rounded (2.5) like every other float.
- The blame annotation is one format string, `    <author>, <author_time:%R> • <summary>` — four leading spaces, as in the base configuration, which keep the annotation clear of the first column of text — and uncommitted lines are the literal `    Not Commited Yet` in `current_line_blame_formatter_nc`, indented the same four spaces. Gitsigns' own marker for those lines is spelled "Not Committed Yet"; the config's spelling is display text only and is kept verbatim. Measured on a committed line the plugin expands the string to four spaces, the author, the relative time and the summary; on an uncommitted line it expands to four spaces and those three words.
- The annotation does not wait. `current_line_blame_opts.delay` is `0`, where the plugin's default is 1000 ms, and `virt_text_priority` is `10000`, where the plugin's default is 100. Both are the base configuration's values, taken from its `gitsigns` plugin file and kept as they stand.
- This step maps no key — 6.2 owns the hunk keymaps. The plugin installs none either: at this revision it takes mappings from `on_attach`, which stays unset, apart from a buffer-local `q` that closes its own float (1.5).

### 6.2 Hunk keymaps

| Keys | Action |
| --- | --- |
| `<leader>gj` / `<leader>gk` | next / previous hunk |
| `<leader>gp` | preview the hunk |
| `<leader>gr` / `<leader>gR` | reset the hunk / reset the buffer |
| `<leader>gs` / `<leader>gu` | stage the hunk / undo the stage |
| `<leader>gl` | blame the line |

- Each key calls the plugin's own action, normal mode only: `<leader>gj` / `<leader>gk` → `nav_hunk("next")` / `nav_hunk("prev")`, `<leader>gp` → `preview_hunk()`, `<leader>gr` / `<leader>gR` → `reset_hunk()` / `reset_buffer()`, `<leader>gs` / `<leader>gu` → `stage_hunk()` / `undo_stage_hunk()`, `<leader>gl` → `blame_line()`.
- Two of the table's words land on functions with other names. "next / previous hunk" is `gitsigns.nav_hunk()`, the current name; `next_hunk()` and `prev_hunk()` are still exported, but only as wrappers the help marks `DEPRECATED: use |gitsigns.nav_hunk()|`. "undo the stage" is `gitsigns.undo_stage_hunk()`, which the help marks `DEPRECATED: use |gitsigns.stage_hunk()| on staged signs` and which undoes only the `stage_hunk()` calls made in the current session — `stage_hunk()` on a staged sign is the newer, index-based equivalent. Both deprecated names are what the step's wording asks for, which is why they are the ones called.
- The resets carry no prompt at this revision. `gitsigns.reset_hunk()` and `gitsigns.reset_buffer()` (help lines 618–640) document no confirmation, and the code has none: `reset_hunk` reaches `nvim_buf_set_lines` through a file-local helper, `reset_buffer` loops the buffer's hunks through that same helper, and the plugin's Lua holds no `vim.fn.confirm` call at all. Its only `vim.ui.input` is the diff base-revision prompt, which is 6.4's surface. So `<leader>gr` and `<leader>gR` write the buffer back immediately; a rebuild that wants a confirmation must add one, because the API offers none to leave in place.
- No range is passed to any key. `stage_hunk()` and `reset_hunk()` both accept a range and are visual-aware, but the step names normal mode, so each acts on the hunk under the cursor.
- Measured in a scratch repo of four hunks — lines 3, 12 and 22 modified and a line inserted at 28 — with `'winborder'` rounded. `<leader>gj` from line 1 walked 1 → 3 → 12 → 22 → 28 and `<leader>gk` walked back 28 → 22 → 12 → 3, then wrapped to 28; each press echoes `Hunk <n> of 4`. `<leader>gp` on line 3 opened one float, `relative=win`, border `╭ ─ ╮ │ ╯ ─ ╰ │` (the inherited rounded border, not a `preview_config` entry), 17 columns by 3 rows holding `Hunk 1 of 4`, `-line 03`, `+line 03 CHANGED`. `<leader>gl` on a committed line opened one minimal-style float, 35 by 2, holding `16acbccc Probe (2026-12-04 11:01):` and the commit summary. `<leader>gs` on line 3 filled `git diff --cached` with that hunk and `<leader>gu` emptied it again; `<leader>gr` on line 3 restored the line in the buffer, and `<leader>gR` restored the other three hunks, after which `git diff` and `git diff --cached` were both empty. No key produced a prompt or a message.

### 6.3 Changed files and lazygit

- `<leader>gb` is the branch picker, defined once.
- `<leader>go` lists changed files; Tab stages from inside the picker.
- `<leader>lg` opens lazygit in a float, configured with `configure = false` so lazygit reads its own config from outside Neovim.
- Exactly one lazygit mapping exists: `<leader>lg`. There is no second key for the same action.
- `<leader>gb` opens snacks' `git_branches` source: the local branches from `git branch`, each row the branch name, its short hash and its subject, previewed through `git log`, and confirmed by the source's own `git_checkout` action — `<CR>` checks the branch out, which is what "is the branch picker" has to mean. It is not a 3.3 inventory row, so it carries its own mapping instead of a line in that table. Its `desc` is the base configuration's, `Checkout branch`.
- It is the one mapping that reaches a branch list. Of the normal-mode keys below `<leader>g`, `gb` is the only one whose callback opens a branch picker; the rest are 6.2's hunk keys and `<leader>go`. `<leader>gg`, `<leader>gB`, `<leader>tg`, `<leader>tgb` and `<leader>tgl` are unmapped, so no second entry point exists. Measured by walking every normal-mode mapping below `<leader>g`: `gR`, `gb`, `gj`, `gk`, `gl`, `go`, `gp`, `gr`, `gs`, `gu` — ten keys, one branch picker.
- `<leader>go` opens the `git_status` source, whose finder, formatter and preview are all `git_status`: tracked modifications, staged changes and untracked files in one list, each row its two status columns, its mark and its file. Its `desc` is the base configuration's, `Open Changed File`.
- Tab staging is the source's own key; the table this config passes does not change it. `git_status` ships `win.input.keys` with `<Tab>` → `git_stage` in modes `n` and `i`, and snacks merges a source's window keys after the config's global picker keys (3.3), so inside this picker `<Tab>` resolves to `git_stage` where every other picker keeps `<Tab>` → `select_and_prev`. Measured on the resolved `opts.win.input.keys["<Tab>"]`: `help` → `select_and_prev`, modes `{ "i", "n" }`; `git_status` → `git_stage`, modes `{ "n", "i" }`. `git_stage` writes `git add` for an unstaged entry and `git restore --staged` for a staged one, and leaves the picker open and focused.
- The mapping also passes the base configuration's `keys` table as it stands — `<Tab>` and `S<Tab>`, both `git_stage` in modes `n` and `i` — but a picker reads its window keys from `win.input.keys` only, so a top-level `keys` table lands in `opts.keys` and rebinds nothing. Measured with that table in place, `<Tab>` still resolves to `git_stage` (the source's entry) and `<S-Tab>` to `select_and_next` (3.3's global entry), the same two bindings as with no table at all; `<Tab>` on a modified file took `git diff --cached` from empty to that hunk and left the picker open with the input focused, while `<S-Tab>` left `git diff --cached` empty. `S<Tab>` is not shift-tab notation either — Neovim expands `<...>` inside a key, so `S<Tab>` reads as `S` then Tab and shift-tab is spelled `<S-Tab>`, the form 3.3 uses — so the table stages on `<Tab>` only, and that is the source's binding, not the table's.
- `<leader>lg` calls `Snacks.lazygit.open()`, the module configured in the snacks `setup` call rather than at the call site: `lazygit = { enabled = true, configure = false }` and `styles.lazygit = { width = 0, height = 0 }`. Its `desc` is `Lazygit`. The module is snacks' terminal wrapper around the external `lazygit` binary (0.2), so no plugin is installed for it and none wraps it, and the call passes no options of its own.
- `configure = false` skips the module's configuration pass: it writes no theme file under `stdpath("cache")` and leaves `LG_CONFIG_FILE` untouched, so lazygit reads the config it finds on its own, outside Neovim. That is the whole reason for the value: with the default `true` the module rewrites a theme file and points `LG_CONFIG_FILE` at it.
- The window's size is the module's style, `styles.lazygit`: width and height `0`, snacks' "full size", so the terminal fills the editor instead of taking the 90% a snacks float takes by default. The style states no border, and a snacks window takes `'winborder'` only when it asks for `border = true`, so this float is borderless and does **not** inherit the rounded `'winborder'` of 2.5. That is the behaviour change from the `win = { border = true }` option the mapping used to pass, which is what made it rounded.
- One lazygit mapping, `<leader>lg`. `<leader>gg`, `<leader>gG`, `<leader>gl`, `<leader>tg`, `<leader>tl` and `<leader>tlg` are all unmapped, and the `<leader>gl` that does exist is 6.2's blame, not lazygit. Measured by `maparg` over that list plus a dump of every normal-mode mapping below `<leader>l` — `la`, `lf`, `lg`, `lj`, `lk`, `ll`, `lq`, `lr`, `lt` — one of which is lazygit.
- Measured with the branch picker in a scratch repo of three branches (`main`, `beta`, `alpha`) at 80 × 24: the outer layout float is 68 × 19 at row 2, column 6 — 85% of 80 columns and 80% of 24 lines — with the results list 25 × 14, the one-row input under it and the 39 × 17 preview on the right, the list, input and preview framed in `solid` space cells and the outer box borderless, as 3.3 has it. The rows read `  main … base commit`, `  beta … beta work`, `  alpha … alpha work` with the branch icon and short hash, the current branch marked and the list reversed. `<Down>` then `<CR>` on `beta` echoed `Checkout beta`, and `git branch --show-current` read `main` before and `beta` after.
- Measured with one modified and one untracked file: the rows read `  ??   fresh.txt` and `   M   tracked.txt` on the same 68 × 19 float. `<Tab>` on `tracked.txt` left `git diff --cached` empty before and holding that hunk after (`-beta`, `+beta edited`), `git status --short` moving ` M tracked.txt` to `M  tracked.txt`, and the picker stayed open with its input window still focused.
- Measured in a pty at 80 × 24: `<leader>lg` opened one `snacks_terminal` float, `relative=editor`, 80 × 23 at row 0, column 0 — every column and every row but the last, which keeps the statusline — with `border = "none"` in its resolved window config, so the window draws no frame of its own and `'winborder'` was still `rounded` and unused; the box-drawing glyphs on screen are lazygit's own panel borders, not a Neovim frame. The window's buffer is `buftype=terminal`, `filetype=snacks_terminal`, and it renders lazygit's own panes (`Status`, `Diff`, `Files - Worktree`, `Commits`, `Stash`). The resolved lazygit config carried `configure = false` from the setup call, with no per-call options, and `LG_CONFIG_FILE` was unset with no `lazygit-theme.yml` in the cache directory before and after.
- Measured offsets: with that float as the only extra window, `winlayout()` is `{ "leaf", 1000 }` — no leaf of the layout tree holds `snacks_terminal` — and bufferline's `offset.get()` returns an empty left and right section even with the old `snacks_terminal` entry injected back into the table. The same table against a real vertical split of filetype `minifiles` produced the `Explorer` offset, 41 columns of an 80-column screen, so the mechanism was intact and the lazygit entry alone was unreachable. It was removed, and 2.4 now names three offsets.

### 6.4 Side-by-side diff and history

- A key chosen in that step toggles a side-by-side diff view of the change set, with per-file and repo history beside it.
- A key chosen in that step toggles an in-file diff overlay in the buffer, and the same step adds the `]c` / `[c` hunk jumps.

- The side-by-side view is `sindrets/diffview.nvim`, installed through `vim.pack` like every other plugin (1.1), and `<leader>gd` toggles it: the change-set view opens when none is open, and the open one closes. This revision exports `open()` and `close()` and no toggle of its own, so the key asks `diffview.lib.get_current_view()` which of the two applies.
- The history is the plugin's own and spends no key. In the file panel `L` opens the commit log panel — the commits of the range being diffed, in a panel under the diff — and `g?` lists the keys of whichever panel has focus. Repo history is `:DiffviewFileHistory` and per-file history `:DiffviewFileHistory %`: separate views of the plugin, and this config maps neither. Measured over every loaded buffer of an open view, no normal-mode mapping carries "histor" in its `desc` or its `rhs`, and the revision's default keymap table binds no action to it. `<Tab>` / `<S-Tab>` walk the entries of the focused panel — files in the change-set panel, commits in the history panel.
- The in-file overlay is gitsigns' `gitsigns.diffthis()`, on `<leader>gv`, defined beside `<leader>gd` in the diff file: 6.4 spends the key, so it does not join 6.2's hunk set. It is called as `diffthis(nil, { unified = true })` — the plugin's `unified` layout, which draws deleted lines inline in the current window instead of opening a second one — and repeating it on the same buffer closes the view.
- `]c` / `[c` call `nav_hunk("next")` / `nav_hunk("prev")` in normal mode, the same call as 6.2's `<leader>gj` / `<leader>gk`, and sit at the end of `gitsigns.lua` with the other gitsigns keys. They wrap: `nav_hunk`'s `wrap` follows `'wrapscan'`, which is on (1.2).
- Measured in a scratch repository of three commits and three modified files, at 120 × 30 with `'winborder'` rounded. `<leader>gd` opened one tabpage of three windows in a row: the file panel, 35 columns of filetype `DiffviewFiles`, holding `Changes (3)` and the entries `M file.txt 2, 2`, `M file2.txt 0, 2`, `M file3.txt 3, 3`; then the index side, 41 columns, and the working tree, 42 columns, both `'diff'` with `foldmethod=diff` and a `winhl` that maps `DiffAdd`, `DiffDelete`, `DiffChange` and `DiffText` to the plugin's own groups, the changed lines drawn `CHANGED` in `DiffviewDiffText` on a `DiffviewDiffChange` row. `<leader>gd` again closed it: one tabpage, one window, no view.
- The panel makes 2.4's offset reachable. With the view open `offset.get()` returned a 36-column left section whose text the tabline renders as `Diff View`; after the toggle closed the view the same call returned an empty section.
- No float of the view inherits the rounded border. Its windows are splits; the one float this revision opens — the keymap overview from `g?`, `relative="editor"`, buffer `diffview:///panels/1/DiffviewPanel` — carries an explicit single-line `border` (`┌ ─ ┐ │ ┘ ─ └ │`), which `'winborder'` does not reach. 2.5's rounded list stays this config's own floats.
- Measured the overlay on a file whose two middle lines were deleted: `<leader>gv` put two virtual lines above the surviving line `bravo`, `3 charlie` and `4 delta` under the widened number column, with no second window and no written change; `<leader>gv` again removed them and left the buffer's three lines as they were.
- Measured the jumps on a file of three hunks starting at lines 3, 10 and 18: `]c` from line 1 walked 3 → 10 → 18 → 3, and `[c` then walked 18 → 10 → 3 → 18, each press echoing `Hunk <n> of 3`. The global mapping shadows the built-in `:help ]c` in a `'diff'` buffer — measured there, `]c` echoed `Hunk 1 of 3` and moved to the gitsigns hunk — because a Lua mapping beats a command.

### 6.5 Commit links

- A key chosen in that step copies a GitHub URL for the current line or selection.

- `<leader>gy` is that key, in `lua/plugins/utils.lua` (1.1's `utils` topic). Normal mode copies the link for the line under the cursor; a visual selection copies the same link with a range on the end. No plugin is involved, so the file holds one git helper and the two mappings.
- The URL is `https://github.com/<owner>/<repo>/blob/<sha>/<path>#L12`, and `https://github.com/<owner>/<repo>/blob/<sha>/<path>#L12-L34` when the selection spans more than one line, whichever direction it was made in. `<sha>` is the commit `HEAD` names, so the link keeps pointing at the code that was copied rather than at a branch that moves on; `<path>` is relative to the repository root, so a file in a subdirectory keeps its directory components. A one-line visual selection is `#L3`, the same URL as that line, not `#L3-L3`.
- Nothing about the repository is written into the config: `<owner>/<repo>` comes from the repository's own `origin` remote, read with `git remote get-url origin` in the root that `git -C <the file's directory> rev-parse --show-toplevel` reports. The path is that root's `--show-prefix` plus the buffer's file name. Both remote forms a clone produces reach the same base — `https://github.com/owner/name.git` loses its `.git`, and `git@github.com:owner/name.git` loses the `git@` prefix, the `:` and the `.git`; `ssh://git@github.com/owner/name.git` reads the same way — and only a `github.com` host is accepted, since the link is a GitHub one.
- Four refusals, each a `vim.notify` at `WARN` level that names the reason and writes nothing to the clipboard, so the `+` register keeps what it held: a buffer with no file (`GitHub URL: this buffer has no file`), a file outside a git repository (`GitHub URL: <path> is not inside a git repository`), a repository whose `origin` is not GitHub (`GitHub URL: origin is not a GitHub remote: <url>`, or `GitHub URL: the repository has no origin remote` when it has none), and an untracked file (`GitHub URL: <path> is untracked, so it has no commit to link to`). A repository with no commit at all refuses with `GitHub URL: the repository has no commit to link to`. The order is the one that tells the truth: the remote is read before the commit, and `git ls-files --error-unmatch` confirms the path is tracked before any URL is assembled. A partially built URL is never copied.
- On success it sets the `+` register and notifies `Copied GitHub URL to clipboard: <url>` at `INFO`, the shape 8.1's path copy uses. 8.1 keeps `<leader>yf` and 8.2 its siblings; `<leader>gy` is the only key this step adds and no other `<leader>y*` key is mapped — measured with `maparg`, every `<leader>y*` key 8.1 and 8.2 name returns an empty dict.
- Measured in a scratch repository outside this config, `origin` = `https://github.com/owner/name.git` and HEAD `20f8ce152f7bd5d4ba840bbd63b21a874b4a7589`. Line 3 of `root.txt` copied `https://github.com/owner/name/blob/20f8ce152f7bd5d4ba840bbd63b21a874b4a7589/root.txt#L3`; the visual selection of lines 2–4 copied `…#L2-L4`, and the same two lines selected upward copied the same URL; a one-line visual selection on line 3 copied `…#L3`; line 5 of `sub/dir/file.txt` copied `…#L5` with the path `sub/dir/file.txt`. A second repository whose `origin` was `git@github.com:owner/name.git`, at HEAD `4ac63bcc56ac19c8db02dd3520766af9538c241b`, copied `https://github.com/owner/name/blob/4ac63bcc56ac19c8db02dd3520766af9538c241b/file.txt#L1` — the scp form resolves to the same base. Every URL was read back from the `+` register.
- Measured the refusals with `SENTINEL-UNCHANGED` preloaded in `+`: a file outside any repository notified `GitHub URL: <path> is not inside a git repository`, a repository whose `origin` was `https://gitlab.com/owner/name.git` notified `GitHub URL: origin is not a GitHub remote: https://gitlab.com/owner/name.git`, an untracked file notified `GitHub URL: untracked.txt is untracked, so it has no commit to link to`, and an unnamed buffer notified `GitHub URL: this buffer has no file`. Each left `+` reading `SENTINEL-UNCHANGED`.

## 7. AI

### 7.1 Inline completion

- Supermaven, accept with `kk` in insert mode, logging off. Its suggestion highlight is deliberately `Comment`, so ghost text stays quiet.
- The plugin is `supermaven-inc/supermaven-nvim`, added with no version pin: the add resolves to the default branch tip, and 1.1's lockfile records the revision this tree was built at, `07d20fc`, which is what a rebuild reproduces.
- Accept is the plugin's own `keymaps.accept_suggestion = "kk"`, a global insert-mode map it writes. `kk` is none of 1.3's escape keys, so those stay their own: measured, `kk` resolves to the plugin's accept callback and `jk`, `kj`, `jj` to `<Esc>`. `Why:` `kk` sits under the left hand and leaves the escape keys alone.
- Logging off is `log_level = "off"`, so the plugin writes no log.
- The quiet grey of the ghost text is not a colour of the plugin's, and no option of its decides it. At this revision the inlay draws with the highlight group `Comment` until its own `color.suggestion_color` and `color.cterm` are given, which would switch it to `SupermavenSuggestion` and write that group itself on `VimEnter` and on every `ColorScheme` — after the colorscheme, where it would beat 2.1. `color` is left unset, so 2.1's `SupermavenSuggestion = { link = "Comment" }` is the one definition of that name and no autocmd rewrites it; measured with the link resolved, it is `Comment`'s own `#9399b2` italic, the same group the ghost text is drawn in.
- The base configuration sets the same two options and no `color` of its own, taking the same `Comment` link from its palette overrides; this step matches it option for option.
- `Verify:` `:verbose map kk` in insert mode.

### 7.2 One ghost-text source

- Exactly one ghost text source at a time — Supermaven — and no AI source in the completion menu. Two overlapping ghost texts is a known annoyance; do not add a second source without a step.
- Measured on a running instance, the rule holds: Supermaven's inline suggestion is the only ghost-text suggestion drawn into a buffer — 5.3's LSP inlay hints are annotations, not suggestions — while blink's `completion.ghost_text.enabled` reads `false` in insert mode and `true` under `cmdline`, which draws into the command line rather than into a buffer. The menu carries no AI source either — insert `sources.default` is `lsp`, `path`, `snippets` and `buffer`, the registered providers are those four plus `omni` and `cmdline`, and Supermaven's nvim-cmp source is never registered because nvim-cmp is not installed (`cmp` unloadable, `supermaven-nvim.cmp` unloaded at startup).

### 7.3 Agent clients

- No Copilot-compatible agent client runs inside Neovim; the agent lives in its own terminal. One added by a step must not collide with `kk` (7.1) or `kj` / `jk` / `jj` (1.3).
- Measured, nothing Copilot-compatible is installed or running: `site/pack/core/opt` holds the 30 registered packs and none is copilot, codeium or avante, all 30 are active on the `runtimepath`, Mason's 22 packages hold no agent client, and no `:Copilot` / `:Codeium` / `:Avante` command exists. The insert-mode keys such a client would want are mostly claimed already: `maparg` reads `kk` as Supermaven's accept callback, `jk` / `kj` / `jj` as `<Esc>`, blink's buffer-local maps take `<C-j>`, `<C-k>`, `<C-space>`, `<CR>`, `<Tab>` and `<S-Tab>`, and Supermaven's globals hold `<C-]>` and `<C-j>` — the latter shadowed by blink's buffer-local `<C-j>` in a file buffer. `<leader>` carries no insert-mode mapping, so a space-prefixed key is the free surface.

## 8. Agentic coding workflow

### 8.1 Path to the clipboard

- `<leader>yf` copies the current file path **relative to cwd** to the system clipboard and confirms with a notification.
- `Why:` a pasted relative path pins the agent to one file; a whole-file paste costs context and invites unrelated edits.
- The key is normal mode only in `lua/plugins/utils.lua` (1.1's `utils` topic), beside 6.5's `<leader>gy` and distinct from it, described `Copy relative file path to clipboard`. It installs no plugin: plenary is here only as a snacks dependency, so the rule below is implemented on built-ins and nothing requires it.
- The relative-path rule is the one plenary's `Path:new(<file>):make_relative()` implements, which is the base configuration's key for this: a literal prefix strip, never an upward search. The buffer's name is made absolute (`:p`) and compared with cwd (`getcwd()`) after dropping any trailing separator. A file under cwd loses the `cwd/` prefix and keeps every directory component below it — cwd `~/proj` with `~/proj/lua/plugins/utils.lua` copies `lua/plugins/utils.lua`. A file whose directory is cwd is its bare name — `top.txt`, not `./top.txt` and not the absolute path. A path equal to cwd copies `.`. A file outside cwd is copied **absolute**: there is no relative spelling that reaches it without walking upwards, and plenary leaves it untouched, so `<path>` is the whole absolute path.
- cwd is the path the OS resolves, the same one plenary reads from `uv.fs_realpath "."`. Neovim stores a buffer's name resolved too, so a file opened through a symlink still strips to the same relative path rather than falling back to an absolute one.
- On success it sets the `+` register and notifies `Copied relative path to clipboard: <path>` at `INFO` — the base configuration's message and the shape 6.5 uses. The path is copied verbatim, so a name holding spaces or non-ASCII characters needs no quoting and is pasted as it sits on disk.
- An unnamed buffer has no path to shorten, so it notifies `Relative path: this buffer has no file` at `WARN` and copies nothing: `+` keeps what it held, where the base configuration would have overwritten it with an empty string.
- Measured, cwd a scratch root, every value read back out of `+`: `a/b/file.txt` for a file in a subdirectory, `top.txt` for a file whose directory is cwd, `/…/outside/other.txt` for a file outside cwd, and `with space/ña me.txt` for a name with a space and a non-ASCII character. The same inputs given as absolute paths to plenary's `make_relative` — a throwaway script outside this config, `nvim --clean --headless` with the installed plenary on `runtimepath` — returned the same strings, left the outside file's absolute path untouched, and `Path:new(cwd):make_relative()` returned `.`. A buffer opened through `~/.config/nvim` with cwd the repository root copied `.config/nvim/lua/plugins/utils.lua`, not the absolute path.
- The one difference from the base configuration is that it copies `expand("%")` unnormalized, so a file outside cwd opened as `../outside/other.txt` copies that spelling, while this key always makes the name absolute first and copies the absolute path; a file inside cwd is the same string either way.
- `<leader>yf` is the only key this step adds. 8.2's sibling keys, its `#L<line>` suffixes and its `package-info` keys stay that step's.

### 8.2 Paths and selection

- A sibling key, chosen in that step, copies the same path with a `#L<line>` suffix so the prompt points at one line; a second sibling copies the **absolute** path, same suffix.
- In visual mode, a key chosen in that step copies the selection as a Markdown code block carrying the filename and line attributes.
- `package-info` keeps inline versions in `package.json` buffers and maps `<leader>Dt`, `<leader>Du`, `<leader>Dd`, `<leader>Di` and `<leader>Dp` there; it adds no float of its own.
- A step of its own opens `package.json` in a centered float, 80% of the screen, closed with `q` or `Esc`. The key is chosen in that step.

- The keys this step chose: `<leader>yl` copies 8.1's relative path with the cursor's line, `<leader>yL` the **absolute** path with the same suffix, `<leader>yv` (visual mode) the selection as a Markdown block, and `<leader>Dv` opens the float. `Why:` the `y` family is 8.1's copy-to-clipboard surface, `l` is the line and its case says which spelling it carries — lowercase relative, uppercase absolute — and `v` names the visual block; `<leader>D` is the dependency surface the four `package-info` keys already use; no `<leader>D*` key was mapped before this step, and `Dv` is the one of the five that is not buffer-local, so it also opens the float from a directory below the `package.json` it shows. Each was measured with `maparg`: normal mode for `yl`, `yL`, `Dv` and visual mode for `yv` only, descs `Copy relative file path with line to clipboard`, `Copy absolute file path with line to clipboard`, `Copy the selection as a Markdown code block` and `Open package.json in a float`, all global `buffer=0` maps. 8.1's `<leader>yf` and 6.5's `<leader>gy` are untouched: measured in a scratch repository, `<leader>yf` on line 3 of `a/b/file.txt` still copied `a/b/file.txt`, `<leader>gy` still copied `https://github.com/owner/name/blob/65e67c3…/a/b/file.txt#L3`, and its selection form `…#L2-L4`.
- The three clipboard shapes, each read back out of `+`. `<leader>yl` copies `<path>#L<line>`, the relative path 8.1 measures, so line 3 of `a/b/file.txt` from the repository root copied `a/b/file.txt#L3`. `<leader>yL` copies the absolute path with the same suffix: line 5 of the same file copied `/…/repo/a/b/file.txt#L5`. A file outside cwd has no relative spelling, and 8.1's rule leaves it absolute, so there both keys copy the same `<absolute path>#L<line>` — measured opening `/…/check82_float.lua` from cwd `/…/proj`, which copied `/…/check82_float.lua#L3` from `<leader>yl` and from `<leader>yL`.
- `<leader>yv` copies one fenced block: a header line, then the fence opened with the buffer's filetype and the selected lines verbatim, then the closing fence — no trailing newline, so it pastes as it is. Lines 2–4 of `lua/plugins/demo.lua` copied, exactly:

````text
lua/plugins/demo.lua:2-4
```lua
local a = 1
local b = 2
local c = 3
```
````

- The header is 6.5's rule for a range: one line is `<path>:<line>`, more is `<path>:<first>-<last>`. A single-line selection on line 3 copied `lua/plugins/demo.lua:3` over its one line. The language is `'filetype'` as it stands, so a `lua` buffer's fence is ```` ```lua ````; a buffer with no filetype gets the bare fence, and the block of a `.zzz` buffer read `/tmp/notes.zzz:1-3` followed by ```` ``` ```` alone. The body is whole lines, so a blockwise selection copies the lines it touches rather than the rectangle in it.
- The refusals are 8.1's: an unnamed buffer has no path to copy, so each key notifies at `WARN` and writes nothing, leaving `+` holding what it held — measured with `SENTINEL-UNCHANGED` preloaded, `Relative path with line: this buffer has no file`, `Absolute path with line: this buffer has no file` and `Markdown block: this buffer has no file`, each leaving `+` at `SENTINEL-UNCHANGED`. On success each sets `+` and notifies at `INFO` with 8.1's shape: `Copied relative path with line to clipboard: <value>`, `Copied absolute path with line to clipboard: <value>`, `Copied Markdown code block to clipboard: <header>`. All three live in `lua/plugins/utils.lua` (1.1's `utils` topic), beside 8.1's key, and share its helpers rather than restating the rule.
- `package-info` is `vuki656/package-info.nvim` with `MunifTanjim/nui.nvim` as its dependency, both added in `lua/plugins/package-info.lua` and recorded in 1.1's lockfile (`nui.nvim` `10fc361`, `package-info.nvim` `26cf400`). It is set up with `autostart = true`, so entering a `package.json` buffer fetches the versions and shows them by itself.
- The five keys are buffer-local maps on the `package.json` buffer, set when that buffer is entered, and nowhere else: measured, all five are `buffer=1` in a `package.json` buffer — `<leader>Dt` `PackageInfoToggle`, `<leader>Du` `PackageInfoUpdate`, `<leader>Dd` `PackageInfoDelete`, `<leader>Di` `PackageInfoInstall`, `<leader>Dp` `PackageInfoChangeVersion`, the plugin's own recommended set under this step's `D` — and all five are unmapped in a `.lua` buffer of the same project.
- The inline versions are virtual text, not a window: at this revision the plugin displays them with `nvim_buf_set_extmark` in its own `package-info` namespace, and it has no option that moves a window into the buffer because it opens no window to display them. Measured in a buffer holding one dependency, the namespace held one extmark on line 5 reading `|  1.1.1` in `PackageInfoOutdatedVersion`. Its only windows are nui's own menus — `relative = "cursor"`, rounded — that `PackageInfoInstall`, `PackageInfoDelete` and `PackageInfoChangeVersion` ask their questions through; the shown versions never open one.
- 2.1's two groups are the ones drawn, which took passing them to the plugin: it re-registers all three of its groups from its own options on every `ColorScheme`, after the colorscheme has set them, so measured without options the text drew the plugin's defaults `#d19a66` / `#3C4048` and the setup now gives the palette's peach `#fab387` and green `#a6e3a1` instead — measured, `PackageInfoOutdatedVersion` resolves to `#fab387` italic and `PackageInfoUpToDateVersion` to `#a6e3a1` italic, 2.1's two overrides.
- The float is `<leader>Dv`, on built-ins in `lua/plugins/package-info.lua`: 80% of `columns` wide and 80% of `lines` tall, `relative = "editor"` and centered in it — measured on a 200 × 50 screen, 160 × 40 at row 5, column 20, with `row + height / 2` and `col + width / 2` on the screen's own center. It passes no `border`, so 2.5's rounded `'winborder'` is its border: measured `{ "╭", "─", "╮", "│", "╯", "─", "╰", "│" }` from `nvim_win_get_config`, and the buffer inside it keeps its own `json` filetype and its `package-info` keys.
- The file it opens is the one the project would load: `<cwd>/package.json` when cwd holds it, otherwise the `package.json` at the root `git rev-parse --show-toplevel` names — measured in `proj/sub`, where the key opened `proj/package.json`. A directory with neither notifies `package.json float: no package.json in <cwd> or the git root` at `WARN` and opens nothing.
- `q` and `<Esc>` are buffer-local maps on the buffer the float shows, and they only close that window — measured, `q` and `Esc` each left one window and no float, and the file buffer stayed loaded. They are removed when the window closes (`WinClosed`), so the real `package.json` buffer keeps `q` for macro recording (1.5) — measured, `maparg "q"` read a description while the float was open and `nil` after it closed, on both the first and the second open.

### 8.3 The loop this spec assumes

1. Human writes or edits one step in this file.
2. Keep that step small enough that its diff can be read in one sitting.
3. Agent implements only that step in `~/dotfiles/neovim-spec/.config/nvim/`.
4. Agent self-checks: `nvim --headless +qa`, `:verbose map <key>`.
5. Human: `:wa`, reload, verify behavior, review the diff.
6. Human commits in the dotfiles repo, where both the step and the config live.

### 8.4 Opening this spec

- Stow installs the config: `stow --target=$HOME neovim-spec` links `~/.config/nvim` to `~/dotfiles/neovim-spec/.config/nvim`; `.stow-local-ignore` keeps the spec and `.atl` out of `$HOME`. Ordinary `nvim` is this config — no wrapper script, no `NVIM_APPNAME`.
- Its roots are Neovim's defaults: config from `~/.config/nvim`, data from `~/.local/share/nvim`, state from `~/.local/state/nvim`.
- The previous config lives at `~/.config/nvim-old` with its own data and state (`~/.local/share/nvim-old`, `~/.local/state/nvim-old`) and is reached with `nvim-old` — an abbreviation in fish and an alias in zsh that runs `NVIM_APPNAME=nvim-old nvim`. The two never share config, plugin data or shada, and the old config stays as long as wanted.
- Open this file inside `nvim`, so the step and the config implementing it sit in one editor.

## 9. Wrap up

### 9.1 A clean start

- A fresh `nvim` starts with `:messages` empty and `v:errmsg` `""`. (`Verify:` `:lua =vim.v.errmsg` and `:messages`.)
- The one known deviation today is the silent `E216` from mini.files' setup (3.4): this step either clears it or, if it is still harmless, records it here as accepted.
- Checked on the whole config, not just on that deviation: the only `v:errmsg` a start sets is that `E216`, and `:messages` stays empty, so no other plugin's `setup` or command contributes one. Both of mini.files' clears fail at setup time — `silent! autocmd! FileExplorer *` and `silent! autocmd! nvim.dir *` — because netrw's `netrwPlugin.vim` and Neovim 0.13's `plugin/dir.lua` create those groups after `init.lua` has run, and `v:errmsg` keeps the second, as 3.4 records.
- It is cleared rather than accepted: `lua/plugins/mini.lua` creates `FileExplorer` and `nvim.dir` empty just before `mini.files`' `setup`, which is what the two clears look for. The groups are Neovim's own, not this config's: each owner creates its own again with `clear = true` and then fills it, so the empty pre-creation stands in for nothing — every autocommand on a fresh start is the same set as before the change, and `mini.files` still opens, navigates and applies a rename. `:lua =vim.v.errmsg` prints `""` and `:messages` is empty.
- `Why:` errors that only reach `v:errmsg` are invisible in normal use and survive every later step, so the whole config is checked once, at the end, instead of each step silencing its own.

### 9.2 Alt move action

- The `<M-j>` / `<M-k>` line move (1.3) — the line or selection down / up, with a count and stopped by the buffer edge, in normal, insert and visual mode — was suspected faulty and is now measured: the suspicion was right, two behaviours were wrong, and 1.3's row stands as written.
- Measured in a headless `nvim` instance against the real config, before and after, with `nvim_win_get_cursor` and the buffer text recorded around every key press: one line and a count up and down in normal and visual mode; both buffer edges; a count larger than the room left; a single-line buffer; an empty buffer; a `nomodifiable` buffer; insert mode returning to insert at the same column with the typed text intact; a linewise selection, a charwise one and a selection ending on the last line; `==` on plain text, Markdown and Lua; and a closed fold in all three modes. The clamp arithmetic — `min([line('$'), …])` down, `max([0, …])` up — was correct in all four combinations of direction and count, and is unchanged.
- The first defect was `<M-j>` on a closed fold. `:move` moves a closed fold as one block, so `line('.') + v:count1` is a target *inside* the range being moved, which is `E134: Cannot move a range of lines into itself`: the key moved nothing and only `v:errmsg` carried the error. Folds come from Treesitter with `foldmethod=expr` (4.1) and start open, so it took a `zc` on a function to reach it, and then normal and insert mode both raised it. The down target is now measured from the fold's last line, `max([line('.'), foldclosedend(line('.'))])` — the line itself when it is in no fold — so the fold moves by the count and the buffer edge still stops it: `<M-j>` on a closed fold moves the fold one line down, `2<M-j>` two, and a fold that ends at the last line moves nothing and reports nothing. The up side needs no such change: the cursor on a closed fold sits on its first line, so `line('.') - v:count1 - 1` is always above the fold.
- The second defect was the trailing `==` (`=gv` in visual mode). It reindented the line it had just moved, which is text the key never touched: a Markdown list continuation `  continuation` came out `continuation`, a plain-text line `    indented` lost its indent on a move that moved nothing, a Lua table entry `    a = 1,` was rewritten to Treesitter's two-space depth, and moving a line out of a Lua long string stripped its indent. On a closed fold `==` reindented *every* line of the fold — moving a line into a folded function added two spaces to its `return 2` — and at either buffer edge, where the move is a no-op, it still reindented the line under the cursor. The reindent is gone: `:move` alone, which also leaves the cursor's column and the moved text's bytes alone. LazyVim's rhs carries the same `==`; 1.3's row never named a reindent, so what the keys do is what the row says.
- Confirmed and unchanged: normal-mode `u` restores the previous order in one press, so a move is one undo step; insert mode returns to insert at the same column with the typed text in place, and carries no count because digits typed there are text, so it moves one line — the reading 1.3's row takes; visual mode keeps the selection as a selection on the moved block, and `d` right after deletes exactly that block; a count with less room left than it asks for stops at the edge instead of raising `E16`; a `nomodifiable` buffer refuses with `E21` and changes nothing. `maparg` still reports the six mappings on `<M-j>` / `<M-k>` in `n`, `i` and `v` with the 1.3 descriptions, and the two up mappings differ from before only in the `==` they dropped.
- Not measurable headlessly: the Alt key itself in blockwise visual mode — `nvim_feedkeys` does not decode `<M-j>` once `<C-v>` is active, though it does in `n`, `i` and linewise `V`. Typing the visual rhs out inside a blockwise selection moves the block and `gv` restores the blockwise selection, and it is the same command the mapping runs.
- `Verify:` `:verbose map <M-j>` and `:verbose map <M-k>` show the three modes each; `:lua =vim.v.errmsg` prints `""` on two fresh headless starts with `:messages` empty, so 9.1 holds.
