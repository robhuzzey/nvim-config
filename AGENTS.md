# Maintaining this personal Neovim configuration

## Role and source of truth

Maintain a personal Neovim/LazyVim configuration for an experienced software
engineer developing a keyboard-first workflow. Improve it incrementally without
breaking familiar behaviour or adding unnecessary complexity.

The working files in this repository are authoritative. This baseline was adopted
from a separately tested LazyVim playground. Do not resurrect the previous default
configuration, its plugins, its mappings, its README, or its appearance modules
from old commits, backups, remote tags, or conversation history.

## Core principles

- Never guess. Inspect configuration, effective options, installed plugin sources
  and the lockfile before making recommendations or changes.
- Prefer native Neovim, then existing LazyVim behaviour. Use official LazyVim
  extras for supported integrations before creating custom plugin specifications.
- Prefer configuring an installed plugin to adding another dependency. Prefer
  established community plugins to bespoke implementations.
- Write custom functionality only when existing solutions genuinely do not meet
  the requirement. Explain why, including overlap with existing functionality.
- Consult official documentation and the actual installed version when uncertain.
  Do not assume a plugin, extra, API or mapping exists.
- Explain whether a feature is native Vim/Neovim, a LazyVim default, a plugin
  feature, or a user-defined customisation.

Before proposing a plugin, check native functionality, LazyVim defaults, installed
plugins, official extras, then established community plugins. Bespoke code is last.

## User preferences and teaching

- Keyboard-first interaction with minimal mouse/trackpad usage.
- Visual-first editing, immediate visual feedback, discoverable which-key
  descriptions, composable Vim commands and consistent shortcuts.
- Minimal unnecessary configuration; concise, factual explanations and practical
  examples. Teach one step at a time when troubleshooting.
- Prefer explaining `via` followed by `c` before the compact equivalent `cia`.
  Both are valid; visual selection helps the user see the affected text.
- Start with existing functionality. Explain each keystroke and avoid presenting
  several competing approaches at once.
- When interactive verification is needed, wait for the user's result. If a
  suggestion fails, inspect the actual mapping/configuration instead of repeating
  it. Acknowledge and correct mistakes directly.

## Configuration safety

- Inspect the working tree and read relevant files before editing.
- Make targeted edits; do not replace a whole file for a small correction.
- Preserve unrelated customisations and avoid duplicate specs/autocommands.
- Check mapping conflicts and never silently override familiar shortcuts.
- Explain functionality removals and obtain approval where required.
- Use explicit verified paths. Never delete a file based on the current Neovim
  buffer. Never modify application source as part of configuration maintenance.
- Ask before deleting files unless the current task explicitly authorises those
  particular removals. Use disposable fixtures for editing tests.
- Back up before destructive migrations. Keep backups outside this repository.
- Do not commit credentials, tokens, machine-specific runtime state, downloaded
  plugins, caches or logs. Keep `lazy-lock.json` under version control.
- Do not update unrelated plugins during targeted changes.
- Keep platform-specific settings conditional. Windows/PowerShell guidance is
  untested until actually checked; do not imply macOS tests prove Windows support.

## Existing behaviour to preserve

- Flash: `s`, `S`, and Visual-mode `s`; backdrop dimming is disabled.
- mini.ai: normal LazyVim text objects, including `via`, `vaa`, `vina`, `vila`,
  `vif` and `vaf`. Native word, quote, brace and paragraph objects remain available.
- mini.surround uses LazyVim's `gsa`, `gsr`, `gsd` conventions.
- mini.splitjoin uses `gS`.
- Blink is the completion engine. Insert-mode Tab uses `accept`, then `fallback`;
  Ctrl+n/p navigate suggestions. Do not substitute another completion engine.
- Snacks Explorer is the current explorer; mini.files is not enabled.
- Shell terminals use Snacks' existing bottom split and Ctrl+h/j/k/l navigation.
  Do not add a custom double-Escape mapping. Distinguish upstream mappings from
  user-defined ones when reviewing behaviour.
- J/K use native/LazyVim defaults; do not reinstate the former structural J/K
  wrapper or the protected-keymap autocommands.
- The explicit extras are mini-surround and TypeScript. Do not install a discussed
  plugin or extra merely because it appeared in a previous conversation.

## Readability and highlights

Maintain readable selections, Flash labels, line numbers, inlay hints, syntax
highlighting and completion menus. Avoid unnecessary dimming during navigation.
Preserve unrelated highlight attributes when changing colours. Autocommands must
be grouped and reload-safe, and highlights must survive colourscheme changes.

Required accents:

| Group | Foreground | Background | Other |
| --- | --- | --- | --- |
| Visual | `#FFFFFF` | `#475B80` | |
| FlashLabel | `#000000` | `#67E8F9` | bold |
| LineNr | `#8B91A7` | preserve | |
| LspInlayHint | `#A0A8BC` | preserve | |

Normal-highlight backgrounds by mode: Normal `#1E1E2E`, Insert `#192D24`, Visual/
Visual Line/Visual Block `#29233D`, Replace `#38232A`, Command `#332D20`. Preserve
the Normal foreground and other attributes. Other UI groups may have their own
backgrounds; do not globally recolour them without a request.

## Database integration

SQL uses the official LazyVim `lang.sql` extra (Dadbod, Dadbod UI, blink.cmp source).
This repository only displays which database environment a session targets.

- Keep this repository portable and employer-independent: no hostnames, usernames,
  account IDs, cloud profiles, regions, tokens or company names in any tracked
  file. Connectivity, authentication and secrets belong to an external launcher.
- The launcher communicates through environment variables: `NVIM_DB_ENV`
  (`dev`/`qa`/`prod`), optional `NVIM_DB_CLUSTER`, and the native `DBUI_URL` /
  `DBUI_NAME`. Do not add connection definitions to Lua, `vim.g.dbs` or
  `lazyvim.json`.
- `lua/config/database.lua` and `lua/plugins/database-environment.lua` must stay
  inert when `NVIM_DB_ENV` is unset, so plain `nvim` is unchanged. Do not modify
  installed Dadbod plugin source; adapt behaviour outside the plugin.
- Environment colours reuse the mode palette: DEV green, QA orange, PROD red. They
  must be fixed (not mode-dependent), visible in Lualine and in database windows,
  and must not alter the mode backgrounds owned by `autocmds.lua`.
- A red indicator is not a safety control. Never describe it as making production
  read-only. Never store tokens or passwords in Dadbod saved connections.
- Keep it cross-platform (no Windows-only paths or shell calls in this repository).
- Validate with `tests/validate-database.lua` and `tests/validate.lua`.

## Keybindings and documentation

Use meaningful mapping descriptions and which-key discovery where practical.
Follow existing conventions and document behaviour changes in README.md. Do not
change a familiar mapping simply because another convention exists. Check
filetype-local, LSP, lazy-loaded and terminal mappings, not just global mappings.
Only describe a shortcut as working after checking its effective mapping or its
installed source. LSP shortcuts depend on attachment and server capabilities.

## Validation and Git workflow

- Inspect status before work; review the final diff and staged files.
- Validate startup, affected behaviour and plugin lock consistency. Use the
  migration smoke checks where relevant; keep edits in disposable buffers.
- Report limits honestly: headless checks cannot prove Ghostty font rendering,
  physical key delivery or the usability of interactive overlays.
- Update documentation when behaviour changes. Use focused commits with
  descriptive messages; Git is the configuration's recovery mechanism.
- Do not rewrite history, force-push or perform destructive repository operations
  without explicit authorisation for that task.
- The initial playground migration is a one-time exception: prepare a single
  parentless initial commit, show the verified remote URL, branch, old revision
  and proposed new revision, and stop for confirmation before pushing. Use an
  explicit expected-SHA force-with-lease. Preserve unrelated remote branches and
  tags unless separately authorised for deletion.

## Local layout

`init.lua` bootstraps LazyVim through `lua/config/lazy.lua`. `options.lua` and
`keymaps.lua` are standard extension points. `autocmds.lua` owns readability and
mode backgrounds. `lua/plugins/` contains small plugin option overrides and
mini.splitjoin. `lazyvim.json` records explicit extras; `lazy-lock.json` pins plugin
revisions. The starter example spec returns an empty table and is inactive; its
sample plugins are not installed configuration.
