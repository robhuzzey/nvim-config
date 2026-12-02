# Personal LazyVim configuration

A keyboard-first, visual-first development environment adopted from the working
`nvim-playground` configuration. The permanent configuration lives in Neovim's
normal configuration directory and launches with `nvim`; no `NVIM_APPNAME` is needed.

The philosophy is to learn composable Vim operations and use LazyVim's existing
tools. Prefer native features, installed plugins and official extras before adding
custom code. Only completion acceptance, Flash dimming and readability colours
are customised here. mini.splitjoin is added for argument/object/array layout.

## Environments and prerequisites

Tested during migration: macOS 14.6 on Apple Silicon, Neovim 0.12.6 with LuaJIT,
LazyVim 16.0.2, zsh and the installed plugin revisions in `lazy-lock.json`.
Ghostty uses JetBrainsMono Nerd Font in its separate terminal configuration.
Terminal font settings are not managed by this repository.

Windows with PowerShell 7 is a future target, **not a tested environment**. No
macOS-only shell path is hardcoded in the editor configuration. Linux is likewise
not validated by this migration. Native dependencies and terminal key delivery
must be checked separately on each platform.

Install these before bootstrapping:

- Neovim 0.12.6 or a compatible newer version. This lockfile includes the newer
  Tree-sitter main branch; do not assume LazyVim's generic minimum supports it.
- Git, network access and authentication for this private repository.
- Node.js and npm for the TypeScript language server (vtsls).
- A working C compiler and tree-sitter-cli for parser compilation.
- curl, unzip and tar for plugin/tool downloads; ripgrep and fd for search/pickers.
- A Nerd Font v3 and a true-colour terminal for icons and colours.
- Optional: lazygit for the Git UI; additional language runtimes only as needed.

See [LazyVim prerequisites](https://www.lazyvim.org/) and the installed plugins'
health checks for platform-specific requirements. Language-server/tool binaries
and parser builds are runtime dependencies, not files to commit here.

## Install on macOS

Install prerequisites with your preferred package manager. For example, with
Homebrew already installed:

```sh
brew install neovim git node ripgrep fd tree-sitter
xcode-select --install
```

The compiler command is only needed if Command Line Tools are missing. Configure
your terminal's Nerd Font separately. Close other Neovim instances before moving
configuration directories, and back up an existing setup rather than merging it:

```sh
stamp=$(date +%Y%m%d-%H%M%S)
if [ -e "$HOME/.config/nvim" ]; then
  mv "$HOME/.config/nvim" "$HOME/.config/nvim.backup-$stamp"
fi
git clone https://github.com/robhuzzey/nvim-config.git "$HOME/.config/nvim"
nvim
```

This example assumes the normal XDG paths and no exported `NVIM_APPNAME`. If
`echo "$NVIM_APPNAME"` prints a value, `unset NVIM_APPNAME` in the launching shell.
Do not replace a customised shell function or alias without inspecting it first.

Lazy.nvim bootstraps itself and installs the declared plugins. Wait for installs
to finish, run `:Lazy restore` to reconcile every plugin with the lockfile, and
restart Neovim. Mason installs the configured language tools; Tree-sitter installs
the configured parsers. Run `:LazyHealth` and the relevant `:checkhealth` checks.
No Copilot authentication is required by this configuration.

## Windows guidance (untested)

Install Neovim, Git, Node/npm, ripgrep, fd, tree-sitter-cli, a compatible C compiler,
and a Nerd Font. Make sure the executables are on PATH in the shell launching
Neovim. Use a true-colour terminal; the Mac's Ghostty setup is not a Windows test.

From PowerShell 7, with Neovim closed and a default configuration path:

```powershell
$configPath = Join-Path $env:LOCALAPPDATA 'nvim'
$backupStamp = Get-Date -Format 'yyyyMMdd-HHmmss'
if (Test-Path $configPath) {
    Move-Item $configPath "$configPath.backup-$backupStamp"
}
git clone https://github.com/robhuzzey/nvim-config.git $configPath
nvim
```

Windows normally uses `%LOCALAPPDATA%\nvim` for configuration and
`%LOCALAPPDATA%\nvim-data` for data. XDG overrides or `NVIM_APPNAME` can change these;
check `:echo stdpath('config')` and `:echo stdpath('data')`. This configuration does
not force PowerShell as Neovim's terminal shell; inspect `:set shell?`. Any future
PowerShell-specific setting must be conditional and tested. Bootstrap with
`:Lazy restore` as above. See [official installation guidance](https://www.lazyvim.org/installation).

## Plugin versions and maintenance

`lazy-lock.json` is copied unchanged from the working playground: 34 plugin
revisions. All installed plugin checkouts matched it during migration. Existing
playground plugin and parser files were copied only to the default runtime data
directory, outside Git. Logs, caches, credentials and session state are not tracked.

- `:Lazy` or Space l: inspect plugins and their loading state.
- `:Lazy restore`: return plugins to the versions recorded in the lockfile.
- `:Lazy update mini.splitjoin`: deliberately update one plugin, then test and
  review the lockfile diff before committing.
- `:Lazy update`: update all plugins only when you intend a broader upgrade.
- `:LazyExtras`: inspect/manage extras; review `lazyvim.json` afterward.
- `:Mason`: inspect language tools. Their versions are separate from the plugin
  lockfile, as are Node, Neovim, compiler and parser binaries.

Do not run broad updates as troubleshooting by default. See the
[lazy.nvim lockfile documentation](https://lazy.folke.io/usage/lockfile).

Explicit extras in `lazyvim.json`:

| Extra | Purpose |
| --- | --- |
| `coding.mini-surround` | Surround editing with LazyVim's `gs` mappings |
| `lang.typescript` | JavaScript/TypeScript/JSX/TSX language support through vtsls |

LazyVim also selects default integrations such as Blink and Snacks Picker/Explorer.
They do not all appear as explicit entries in `lazyvim.json`. mini.files is not
installed. Neither Copilot nor the old JSX-specific plugin is enabled.

## Installed plugins

Every name below is present in the lockfile; loading is lazy where LazyVim specifies it.

| Plugins | Purpose |
| --- | --- |
| LazyVim, lazy.nvim | Base configuration and plugin manager |
| blink.cmp, friendly-snippets | Completion and snippet definitions |
| flash.nvim | Labelled navigation and Tree-sitter structural selection |
| mini.ai | Extended text objects, including next/previous selections |
| mini.surround | Add, replace and delete surroundings |
| mini.splitjoin | Split/join argument, object and array layouts |
| mini.pairs | Automatic matching delimiters |
| mini.icons | Filetype/UI icons |
| snacks.nvim | Explorer, pickers, terminals, dashboard and other LazyVim utilities |
| which-key.nvim | Discoverable mapping hints |
| nvim-treesitter, nvim-treesitter-textobjects | Syntax parsing, highlighting, folds and structural objects/motions |
| nvim-ts-autotag | Automatic HTML/JSX closing-tag editing |
| nvim-lspconfig, mason.nvim, mason-lspconfig.nvim | Language-server configuration and tool management |
| lazydev.nvim | Lua configuration development support |
| conform.nvim, nvim-lint | Formatting and lint integration; actual tools depend on filetype/project |
| ts-comments.nvim | Context-aware support for native commenting |
| gitsigns.nvim | Git hunks/signs in buffers |
| grug-far.nvim | Search and replace UI |
| todo-comments.nvim | TODO-style comment highlighting/navigation |
| trouble.nvim | Diagnostics and related lists |
| bufferline.nvim, lualine.nvim | Buffer tabs and status line |
| noice.nvim, nui.nvim | Command/message UI and its UI dependency |
| tokyonight.nvim, catppuccin | Installed themes; TokyoNight is active by default |
| persistence.nvim | Session persistence |
| plenary.nvim | Shared plugin utilities |

## Directory structure

```text
init.lua                       LazyVim bootstrap
lazyvim.json                   Explicit extras and LazyVim metadata
lazy-lock.json                 Plugin revisions
lua/config/lazy.lua            Plugin manager setup
lua/config/options.lua         Standard user option extension point
lua/config/keymaps.lua         Empty user mapping extension point
lua/config/autocmds.lua        Readability highlights and mode backgrounds
lua/config/database.lua        Database environment label, colours and winbar (inert by default)
lua/plugins/database-environment.lua  Lualine database environment component (inert by default)
lua/plugins/blink.lua          Tab accepts completion, then falls back
lua/plugins/flash.lua          Disable Flash backdrop dimming
lua/plugins/mini-splitjoin.lua  Enable mini.splitjoin (gS)
lua/plugins/example.lua        Inactive starter examples; returns {}
tests/validate.lua             Disposable-instance migration checks
tests/validate-database.lua    Database environment indicator checks
AGENTS.md                      Standing maintenance and safety guidance
```

`.neoconf.json` and the inactive example spec came from the playground itself.
They are retained as source files, not evidence that neoconf/neodev or the example
plugins are active. There is no `after/` query override directory in this baseline.

## Keyboard reference

Space is the leader. Unless stated otherwise, begin in Normal mode. Origins:
**N** = native Neovim; **L** = LazyVim default mapping; **P** = plugin behaviour;
**U** = user-defined override. L/P means LazyVim maps a plugin feature.
LSP operations require a suitable attached server and capability.

### Modes and visual-first editing

| Keys | Behaviour | Origin |
| --- | --- | --- |
| Escape | Return to Normal; LazyVim also clears search/snippet state | N/L |
| i / a | Insert before / after cursor | N |
| I / A | Insert at first nonblank / end of line | N |
| o / O | Open a line below / above | N |
| v / V / Ctrl+v | Character / line / block Visual selection | N |
| gv | Restore last Visual selection | N |
| o in Visual mode | Move the active end of the selection | N |
| c / d / y after selecting | Change / delete / yank selection | N |
| p / P | Paste after / before | N |
| u / Ctrl+r | Undo / redo | N |
| R | Enter Replace mode | N |
| : | Enter a command | N |
| Ctrl+s | Save and return to Normal | L |

For example: `via` selects an argument; inspect it, then press `c` to replace it.
Once comfortable, `cia` combines the same selection and change.

### Flash and text objects

| Keys | Behaviour | Origin |
| --- | --- | --- |
| s, type search text, then a displayed label | Flash jump | L/P: Flash |
| S, then a displayed label | Select a Tree-sitter structure | L/P: Flash |
| vs, type text, then a label | Extend a Visual selection towards a target | N + L/P |
| via / vaa | Select inside / around argument | P: mini.ai |
| vina / vila | Select next / previous argument | P: mini.ai |
| vif / vaf | Select inside / around function (requires parser/query) | L/P: mini.ai + Tree-sitter |
| viw / vaw | Select inside / around word | N |
| vi" / va" | Select inside / around double quotes | P: mini.ai enhances native-style objects |
| vi{ / va{ | Select inside / around braces | P: mini.ai enhances native-style objects |
| vip / vap | Select inside / around paragraph | N |
| ]f / [f | Next / previous function start where captures exist | L/P: Tree-sitter textobjects |

Next/previous objects are mini.ai's `in`/`il` prefixes. They deliberately take
precedence over overlapping native mappings in newer Neovim versions. `S` and `s`
replace their native editing meanings in the mapped modes. Use `cl` or `cc` for
native character/line changes instead. The old custom J/K block motions are not
part of this baseline: J joins lines, and K is LSP hover when available.

### Surround and split/join

| Keys | Behaviour | Origin |
| --- | --- | --- |
| gsaiw" | Surround a word with double quotes | L/P: mini.surround |
| Visual selection, then gsa" | Surround the selection with double quotes | L/P: mini.surround |
| gsr"' | Replace surrounding double quotes with single quotes | L/P: mini.surround |
| gsd" | Delete surrounding double quotes | L/P: mini.surround |
| gS | Toggle a supported structure between one and multiple lines | P: mini.splitjoin |

Surround operations leave the inner text intact. Split/join works on delimiters
near the cursor; it is not a general code formatter.

### Completion (Insert mode)

| Keys | Behaviour | Origin |
| --- | --- | --- |
| Tab | Accept selected visible completion; otherwise normal fallback/indent | U/P: Blink |
| Ctrl+n / Ctrl+p | Next / previous completion item | P: Blink preset |
| Enter | Accept completion when applicable, otherwise newline | L/P: Blink enter preset |
| Ctrl+Space | Show completions / documentation | P: Blink |
| Ctrl+e | Cancel completion, otherwise fallback | P: Blink |
| Ctrl+t / Ctrl+d | Increase / decrease indentation | N |

The first item is normally preselected. The custom Tab mapping is `accept` then
`fallback`, not `select_and_accept`: if the list has no selected item, it falls
back. Tab no longer uses LazyVim's snippet-forward/AI-accept chain. These are
Insert-mode settings; command-line completion has its own preset. This setup has
no AI suggestion provider configured.

### Search, files and buffers

| Keys | Behaviour | Origin |
| --- | --- | --- |
| /pattern, Enter | Search forward | N |
| ?pattern, Enter | Search backward | N |
| n / N | Next / previous result (LazyVim makes direction consistent) | L |
| * / # | Search word under cursor forward / backward | N |
| gg / G | First / last line | N |
| Ctrl+o / Ctrl+i | Older / newer jump location | N |
| Space Space | Find project files | L/P: Snacks |
| Space / | Search project text | L/P: Snacks |
| Space , | Choose a buffer | L/P: Snacks |
| Shift+h / Shift+l | Previous / next buffer | L |
| Space b d | Close buffer while preserving layout (does not delete disk file) | L/P: Snacks |
| Space e / Space E | Explorer rooted at project / current directory | L/P: Snacks |

Inside the Snacks Explorer list: `j/k` navigate; `l` opens an item or directory;
`h` closes a directory; Backspace moves up; `H` toggles hidden files and `I`
toggles ignored files. `a` adds, `r` renames, `y` copies a path, and `d` requests
**disk-file deletion**. That last operation is different from closing a buffer;
review its prompt and target carefully. These are plugin-local mappings.

### Registers, macros and folds

| Keys | Behaviour | Origin |
| --- | --- | --- |
| "ayy / "ap | Yank line to register a / paste register a | N |
| "+y after a selection / "+p | Yank to / paste from OS clipboard, with provider support | N |
| :registers | Inspect registers | N |
| qa, editing commands, q | Record commands into macro register a | N |
| @a / @@ | Play macro a / replay last macro | N |
| za / zo / zc | Toggle / open / close fold | N |
| zM / zR | Close / open all folds | N |
| gcc / gc after selecting | Comment line / selection | N + P: ts-comments |

LazyVim normally integrates the OS clipboard outside SSH. Treesitter computes
syntax folds where a parser and fold query exist; folds start open. Arbitrary
Visual `zf` requires `:setlocal foldmethod=manual` first. Switching back to
`:setlocal foldmethod=expr` regenerates syntax folds and loses manual additions.

### LSP, refactoring and windows

| Keys | Behaviour | Origin |
| --- | --- | --- |
| gd / gr / gI / gy | Definition / references / implementation / type definition | L/LSP |
| K / gK | Hover / signature help | L/LSP |
| Space c a / Space c r | Code action / rename symbol | L/LSP |
| Space c f | Format buffer or selection | L/P: Conform |
| Space c d / ]d / [d | Line diagnostics / next / previous diagnostic | L |
| Space c l | Inspect LSP configuration | L/P: Snacks |
| Space - / Space \| | Split below / right | L |
| Ctrl+h/j/k/l in Normal mode | Focus left / down / up / right window | L |
| Space w m | Maximise / restore current window | L/P: Snacks |
| Space w d | Close window | L |
| Ctrl+/ | Focus/hide project terminal | L/P: Snacks |
| Space f t / Space f T | Toggle terminal at project root / current directory | L/P: Snacks |
| Ctrl+h/j/k/l in terminal typing mode | Focus adjacent editor/split window | L/P: Snacks |
| Ctrl+\ then Ctrl+n | Native escape from terminal typing to Normal mode | N |

The normal shell terminal opens in a bottom split using Snacks' existing defaults.
Ctrl+k returns from that split to the editor above. Hiding keeps its process alive
within the Neovim session. No custom double-Escape mapping has been added; upstream
Snacks still supplies its own Escape handling. A command-specific terminal may use
a floating layout, and its navigation behaviour can differ from a shell split.

## Mode colours and readability

`lua/config/autocmds.lua` changes the Normal highlight background on ModeChanged,
preserving its foreground and other attributes. It reapplies colours on ColorScheme.
Other UI groups (statusline, floating windows, terminal colours) can have their own
backgrounds; this is not a replacement theme or a mode-coloured cursor system.

| Mode | Background |
| --- | --- |
| Normal | `#1E1E2E` |
| Insert | `#192D24` |
| Visual / Visual Line / Visual Block | `#29233D` |
| Replace | `#38232A` |
| Command | `#332D20` |

Visual selections use `#475B80` / white; Flash labels use `#67E8F9` / black and
bold; line numbers use `#8B91A7`; inlay hints use `#A0A8BC`. Unrelated highlight
attributes are preserved. The PersonalReadability augroup prevents duplicate
autocommands when the file is reloaded. Flash's backdrop remains disabled.

## Database environment indicator

SQL support comes from the official LazyVim `lang.sql` extra (vim-dadbod,
vim-dadbod-ui, vim-dadbod-completion, blink.cmp source). This configuration adds
only a display layer for it; it contains no connection details and no credentials.
Connectivity, authentication and secrets belong to whatever launches Neovim.

A launcher can set these environment variables before starting `nvim`:

| Variable | Meaning |
| --- | --- |
| `NVIM_DB_ENV` | Environment key: `dev`, `qa` or `prod`. Any other value gets a neutral style. |
| `NVIM_DB_CLUSTER` | Optional free-text label shown after the environment. |
| `DBUI_URL`, `DBUI_NAME` | Native vim-dadbod-ui variables that define one connection (see `:help dadbod-ui`). |

When `NVIM_DB_ENV` is set, a bold label (for example `󰆼 PRODUCTION · Green`) appears:

- in Lualine, as the first item after the mode (`lua/plugins/database-environment.lua`);
- in a winbar on Dadbod UI, query and result windows only (`lua/config/database.lua`).

Colours are fixed, so they do not change with Vim mode, and reuse the mode palette:
DEV green (`#192D24` / `#A6E3A1`), QA orange (`#332D20` / `#FAB387`), PRODUCTION red
(`#38232A` / `#F38BA8`). The highlight group is `DatabaseEnvironment`; it is
reapplied on ColorScheme, and the `DatabaseEnvironment` augroup is reload-safe.
Without `NVIM_DB_ENV`, Neovim behaves exactly as before. Nothing here is
platform-specific. A red label does not make a connection read-only; use a
database-enforced read-only account for production.

Check it with `nvim --headless -u NONE -i NONE -n -l tests/validate-database.lua`
(NVIM_APPNAME unset). It starts separate instances with and without the variables
and does not touch any database.

## Validation and troubleshooting

From this directory, with NVIM_APPNAME unset:

```sh
nvim --headless -u NONE -i NONE -n -l tests/validate.lua
```

This starts a separate instance with the default configuration. It uses unnamed
buffers and a temporary shell, not application files; clipboard integration is
disabled only inside that test instance. It checks startup and locked revisions,
effective mappings, text objects, surround, split/join, actual mode backgrounds,
highlight reloads, completion acceptance/fallback, terminal navigation and Explorer.
It is a macOS-tested check, not proof of Windows support.

Useful interactive diagnostics:

- Wrong configuration: `:echo stdpath('config')`, `:echo $NVIM_APPNAME`, and inspect
  `type nvim`/`Get-Command nvim` in the launching shell.
- Mapping conflict: `:verbose nmap s`, `:verbose xmap S`, `:verbose imap <Tab>`,
  or `:verbose tmap <C-k>`. LSP and filetype-local mappings depend on context.
- Missing plugins: `:Lazy`, then `:Lazy restore`; check `:messages` for errors.
- Language support: `:set filetype?`, `:checkhealth vim.lsp`, `:Mason`; TypeScript
  projects should have package.json/tsconfig.json where appropriate.
- Parser issues: `:checkhealth nvim-treesitter`, inspect parser installation and
  compiler availability. Do not assume highlighting means an LSP is attached.
- Readability: inspect `:hi Visual`, `:hi FlashLabel`, `:hi Normal`. Try changing
  colourscheme and confirm the custom accents return.
- Completion: distinguish Insert mode from command-line completion. Check whether
  an item is selected before expecting Tab acceptance.
- Terminal Ctrl+k: it navigates split terminals; check which window/layout has
  focus and whether Ghostty intercepts the physical key.
- Health: `:LazyHealth`, `:checkhealth lazy blink.cmp snacks mason vim.treesitter`.
  Missing optional integrations should not trigger unrelated plugin installs.

Manual acceptance checklist: open a TSX project; try `s`, `S` and `vs`; inspect
label/selection readability; switch through Insert, all three Visual modes,
Replace and command entry; try Tab and Ctrl+n/p; open the bottom terminal and
return with Ctrl+k; use Explorer and `gS`. These UI/physical-key checks are not
claimed as automated visual verification.

Migration checks passed for TypeScript/TSX language-server attachment, parsers,
completion and the editing controls above. Health checks also report optional
missing tools: LuaRocks (no configured plugin requires it), lazygit, image/PDF/math
renderers, and runtimes for unrelated languages. These were not installed. The
headless checks cannot verify terminal graphics support or the dashboard visually.

## Backups, rollback and migration history

Use Git for normal recovery: review `git diff`, make focused commits and push
tested changes. Before a risky change, archive the configuration outside the repo:

```sh
mkdir -p "$HOME/.config/nvim-backups"
tar -czf "$HOME/.config/nvim-backups/nvim-$(date +%Y%m%d-%H%M%S).tar.gz" \
  -C "$HOME/.config" nvim
```

For an ordinary committed regression, first save uncommitted work, use
`git revert <commit>` to create a recoverable reversal, then restart Neovim and
run `:Lazy restore`. For an archive restore, close Neovim, move the current config
to a new backup name, and extract the chosen archive into the parent directory.
Inspect archive contents first and use explicit paths; do not delete the active
buffer's file or overwrite unreviewed application files.

The one-time playground migration replaces the old default branch with a
parentless initial commit; it does not merge old configuration. Unrelated remote
branches/tags are retained, including the historical `before-refactor` tag. This
means old history can remain reachable through those tags even though it is not
an ancestor of the new main branch.

Verified local migration backups are outside this repository under
`~/.config/nvim-backups/playground-migration-20261201-214837/`:

- `nvim.tar.gz` and `nvim-playground.tar.gz`: complete pre-migration configurations,
  including their Git metadata; checksums are recorded in `manifest.json`.
- `default-working-tree/`: old default configuration and original local Git history.
- `default-runtime-lazy/` and `default-runtime-site/`: old plugin/parser runtime.

The original `~/.config/nvim-playground/` and its runtime remain intact. No shell
alias/function or exported NVIM_APPNAME referencing it was found in the inspected
zsh startup/custom files or Ghostty configuration, so none needed removal.
The old default's Copilot, J/K overrides, JSX plugin, .NET extra, custom cursor/
statusline modules and old tests are not part of this baseline.

For full local rollback, close Neovim and preserve the migrated config/runtime in
new backup directories. Restore `default-working-tree/` to `~/.config/nvim/` and
the saved runtime directories to their original `~/.local/share/nvim/` locations.
Do not push the old branch automatically: any subsequent remote history change
requires a separate explicit decision.
