# nvim-config

Neovim configuration for the trantor workstation. It lives in its own repository
so the Lua tree keeps a history separate from the NixOS configuration that
deploys it.

## Layout

| Path | Purpose |
|------|---------|
| `init.lua` | Entry point: loads the numbered `lua/*.lua` modules in order |
| `lua/00-settings.lua` … `lua/75-*.lua` | Ordered config modules |
| `lua/plugins/` | lazy.nvim plugin specs, grouped by area |
| `lua/lusty/` | Lusty pickers (native Rust backend) plus their theme |
| `ftplugin/` | Filetype-local settings |
| `luasnippets/` | LuaSnip snippets |
| `lazy-lock.json` | Committed pin snapshot (see Lockfile) |

## Deployment

The config is consumed live. `modules/user/neovim.nix` in the host repository
(`/etc/nixos`) links every top-level entry of this checkout into
`~/.config/nvim`, so an edit applies on the next Neovim start with no rebuild.
The checkout is expected at `~/src/nix/nvim-config`; the host evaluates that
directory directly, so a missing or relocated checkout fails the build instead
of silently deploying an empty config.

The host repository keeps everything that is not Lua: the `neovim-nightly`
package, `NVIM_APPNAME`, and the binaries the config shells out to (LSP servers,
formatters, linters, DAP adapters, `ripgrep`, `fd`, `tree-sitter`).
Language-scoped servers come from the per-language devshells or are fetched on
demand.

## Lockfile

lazy.nvim writes its live lock to `~/.local/state/nvim/lazy-lock.json`
(`lua/01-plugins.lua`), never into this tree. The committed `lazy-lock.json` is
a snapshot of that file: refresh it with `just nvim-lock-sync` in the host
repository after a `:Lazy sync`, review the diff, and commit it here.

## Project-local settings

`init.lua` reads an optional `.nvim.lua` from the project root, searching upward
from the working directory. The file is loaded through `vim.secure.read()`, so a
new file is trusted once — Neovim prompts, or `:trust` after the headless
message — and remembered by content hash; another checkout cannot run code
silently.

The host repository (`/etc/nixos`) keeps its lint and format configs under
`tooling/`. Its `.nvim.lua` passes those paths to nvim-lint (`ruff`, `selene`)
and conform (`ruff_fix`, `ruff_format`), so buffer-level linting and formatting
match `just lint` and `nix fmt`. Checkouts without the file are untouched.

## Checks

None. The host's lint gate treats this tree as vendored data, so no Lua
formatter or linter runs over it; formatting is manual (`stylua`).
