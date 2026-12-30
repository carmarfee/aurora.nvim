# Aurora.nvim

A dark Neovim colorscheme with a muted indigo background, cyan functions and mint strings. Load it with `:colorscheme aurora`. No setup required.

![Aurora with the Go example](docs/aurora-rain.png)

## Try it locally

Use Neovim 0.11 or later. From the root of this checkout, run

```sh
nvim --clean -S examples/preview.lua
```

This opens [rain.go](examples/rain.go) with Neovim's bundled Go syntax and session-only display settings. No plugin manager or Go compiler is needed. Run `:Inspect` on a token to see its groups. Try `:colorscheme habamax`, then `:colorscheme aurora` to switch back.

The preview image uses the RGB colors and text cells reported by Neovim. The preview respects Neovim's terminal detection. In 256-color terminals Aurora uses approximate colors, including a charcoal background. Fonts, cursor rendering and italic or undercurl support depend on your terminal.

### Indigo backgrounds in macOS Terminal

Check `:set termguicolors?` in the preview. If it shows `termguicolors`, the standard preview already uses the RGB palette. If it shows `notermguicolors`, you can use the standard preview in a true-color terminal such as VS Code's integrated terminal, or use the optional macOS profile below.

1. In Terminal → Settings → Profiles, [import](https://support.apple.com/guide/terminal/trml4299c696/mac) [Aurora.terminal](examples/Aurora.terminal). This file contains colors and profile metadata only.
2. Open a new window using the Aurora profile. You can leave the default profile unchanged.
3. From the root of the checkout, run `nvim --clean -S examples/terminal.lua`.

This preview sets `vim.g.aurora_terminal_profile = true` before loading Aurora. The canvas uses the profile background, the current line uses ANSI 8 and the status bar uses ANSI 0. Only enable this option with the matching profile. Syntax colors still use the standard 256-color approximations.

## Choose a variant

![The same Go code in deep, night and mist, from left to right](docs/aurora-variants.png)

In a true-color terminal run `nvim --clean -S examples/variants.lua`. Try `:AuroraVariant deep`, `:AuroraVariant mist` and `:AuroraVariant night`. Press Tab after `:AuroraVariant ` to complete the name. This demo-only command starts each variant with its defaults.

| Variant | Canvas | Cursor line | Status bar | Comments and line numbers |
| --- | --- | --- | --- | --- |
| `deep` | `#1A1633` | `#342963` | `#2A234E` | `#A59CCB` |
| `night` (default) | `#201F37` | `#35315A` | `#2C2A4B` | `#ABA5CF` |
| `mist` | `#26283B` | `#353950` | `#2E3147` | `#B1ADD3` |

To customize Aurora, call `setup` after adding the plugin to your runtime path and before loading the colorscheme.

```lua
require("aurora").setup({
  variant = "deep",
  italic_comments = false,
  palette = { line = "#424268" },
})
vim.cmd("colorscheme aurora")
```

Each `setup` starts from the defaults, applies the chosen variant, then merges your palette overrides. Here the canvas and status bar come from `deep`, and only the cursor line uses the custom color. Use any [base palette key](lua/aurora/palette.lua) with a `#RRGGBB` value. Palette roles keep their assigned 256-color indexes across variants and RGB changes. Unknown options or invalid colors raise an error and leave the previous configuration intact.

`setup` saves settings for this session. Run `:colorscheme aurora` to apply them or reapply them after switching themes. To restore defaults, run `:lua require("aurora").setup()` followed by `:colorscheme aurora`.

Aurora uses dark palettes only. Switching to Aurora from a light theme sets `background=dark`. Changing `background` while Aurora is active leaves the palette in place and lets Neovim adjust its fallback groups. Switching back to `dark` keeps your variant and overrides.

## Customize the background and text

Run `nvim --clean -S examples/customize.lua` from the project root. Try `o` to compare the declaration and call of `track` and the three match samples. Toggle `t` for transparency, `b` for bold and `i` for italics. Press `r` to reset or `:qa!` to exit. These mappings only exist in the read-only demo buffer. Its labels and marked ranges use real highlight groups with no required parsers or plugins.

![Aurora with per-group overrides enabled](docs/aurora-customize.png)

| Option | Default | Scope |
| --- | --- | --- |
| `transparent` | `false` | Let the terminal paint the canvas and unused tab strip. Selection, cursor line, diffs, floats and status bars keep their backgrounds. Window opacity is a terminal setting. |
| `bold` | `true` | Allow Aurora's bold styles, including declarations and matches. |
| `italic` | `true` | Allow Aurora's italic styles, including hints and parameters. |
| `italic_comments` | `true` | Allow italic comments when `italic` is enabled. |
| `highlights` | `{}` | Apply per-group overrides last, including explicit exceptions to the switches. |

```lua
require("aurora").setup({
  transparent = true,
  bold = false,
  italic = false,
  highlights = {
    Comment = { fg = "string", italic = true },
    ["@function"] = { bold = true },
    ["@function.call"] = { fg = "#FFBD86", underline = true },
    PmenuMatch = { fg = "number" },
    BlinkCmpLabelMatch = { fg = "type", underline = true },
    AuroraBadge = { fg = "bg", bg = "string", bold = true },
    MyLabel = { link = "AuroraBadge" },
  },
})
vim.cmd("colorscheme aurora")
```

### How overrides work

Use `palette` to change all uses of a color role. Use `highlights` to change one group. Aurora builds its native and enabled plugin styles, applies the background and typography switches, then applies your overrides. A new group takes effect wherever you use its name, for example in a status line with `%#AuroraBadge# AURORA %*`.

- A partial override keeps the other attributes of an Aurora group. Set `bold = false` to remove just the weight, `bg = "NONE"` to remove the background, or `GroupName = {}` to clear the definition.
- A link such as `MyLabel = { link = "AuroraBadge" }` follows its target live. A style override on an existing link copies the target's final Aurora style, applies your changes and detaches that group. In the example above Snacks follows `PmenuMatch` while Blink gets its own color and underline. Groups outside Aurora start from an empty style.
- `fg`, `bg` and `sp` accept a palette role, `#RRGGBB` or `"NONE"`. Literal RGB foregrounds and backgrounds use the closest xterm cube or gray color in 256-color mode. Set `ctermfg` or `ctermbg` to an integer from 0 to 255 for an exact index.
- Boolean attributes include `bold`, `italic`, `underline`, `undercurl`, `underdouble`, `underdotted`, `underdashed`, `strikethrough`, `reverse`, `standout` and `nocombine`. Rendering depends on the terminal and font.
- Group names are case-insensitive. Duplicate names, circular links within the configured groups and mixing `link` with other attributes are rejected during `setup`.

## Third-party highlights

Aurora defines optional plugin groups by name. Loading the theme never installs, loads or configures a third-party plugin. All three integrations default to `true`. To let a plugin supply its own defaults, turn off its integration and reload the scheme.

```lua
require("aurora").setup({ integrations = { blink = false } })
vim.cmd("colorscheme aurora")
```

Each demo runs in its own session from the project root. The shortcuts below are local to the demos. Quit with `:qa!`.

| Option and preview | Run | Try |
| --- | --- | --- |
| [`blink` · blink.cmp](docs/aurora-blink.png) | `nvim --clean -S examples/blink.lua` | Press `A`, type `rai`, then move with Ctrl-N/P. Watch the ghost text. Accept with Ctrl-Y or cancel with Ctrl-E. |
| [`gitsigns` · gitsigns.nvim](docs/aurora-gitsigns.png) | `nvim --clean -S examples/gitsigns.lua` | Press `gp` to preview the edit. Use `[c` or `]c` to navigate, `gl` for line backgrounds and `gn` for number colors. Requires Git. The lab uses a temporary repository and makes no commits. |
| [`snacks` · snacks.nvim](docs/aurora-snacks.png) | `nvim --clean -S examples/snacks.lua` | Press Tab to mark a file and preview the next. Enter closes the picker. Use a wide terminal for the side preview. |

The demos look in `stdpath("data") .. "/lazy/"` for `blink.cmp`, `gitsigns.nvim` and `snacks.nvim`. For other locations set `AURORA_BLINK`, `AURORA_GITSIGNS` or `AURORA_SNACKS` to the absolute path of the corresponding checkout. The theme itself needs none of these paths.

Both completion and picker matches link to `PmenuMatch`. Their current rows link to the background-only `Visual` group so matched letters keep their color. [Gitsigns](lua/aurora/integrations/gitsigns.lua) separates gutter symbols from line backgrounds and word-level edits. The [Snacks integration](lua/aurora/integrations/snacks.lua) also covers selected Dashboard, Indent, Input and Notifier groups.

## Explore the editor UI

Run `nvim --clean -S examples/ui.lua` from the project root. This lab uses scratch copies of `rain.go`. It needs no plugins or language server.

- Press `za` on line 6 to open or close the fold. The type labels on lines 14 and 15 are simulated inline text. Use `:echo getline(14)` to see the underlying Go code.
- Type `12G`, then `i` and Ctrl-N for native keyword completion. Cancel with Ctrl-E, then Esc.
- Press `gt` for a two-window diff. Use `]c` and `[c` to move between changes, Ctrl-W then `w` to switch sides, and `gT` to go back. Quit the lab with `:qa`.

![Aurora showing a native two-window diff](docs/aurora-ui-diff.png)

The green row exists only on its side. The red dashes fill the corresponding gap on the other side. A changed line uses two blue shades to distinguish the entire line from the specific edits. The [native UI rules](lua/aurora/ui.lua) keep syntax foregrounds on added and changed lines.

To experiment with per-window colors, run `:setlocal winhighlight=WinBar:TabLineSel,WinBarNC:TabLineSel` on one side. Reset it with `:setlocal winhighlight=` in the same window.

## Explore Tree-sitter captures

Run `nvim --clean -S examples/treesitter.lua` from the project root. This optional lab opens one tab per available sample (Go, Dart, Kotlin and Lua). Use `gt` to switch tabs, `:Inspect` to see captures and `:InspectTree` to explore the tree. The demo-only command `:AuroraCalls` toggles the call color between cyan and orange. Declarations stay bold cyan.

In the Go tab, try `:EditQuery go`, then `:read examples/track.scm`. Move the cursor onto each capture in the query editor to see which occurrence of `track` it matches. Close the query editor with `:q!`.

The demo loads parsers and queries from Neovim's runtime and an optional directory at `stdpath("data") .. "/aurora-lab"`. It skips missing languages. The theme and the basic preview require no additional parsers.

To reproduce all four tabs, use a separate Neovim 0.12 session with [this nvim-treesitter revision](https://github.com/nvim-treesitter/nvim-treesitter/tree/4916d6592ede8c07973490d9322f187e07dfefac) on the runtime path and its build dependencies available. Run the following Lua once, then restart the demo. This installs language support into the lab directory only.

```lua
local ts = require("nvim-treesitter")
ts.setup({ install_dir = vim.fn.stdpath("data") .. "/aurora-lab" })
ts.install({ "go", "dart", "kotlin", "lua" }):wait(150000)
```

## Explore semantic highlighting with gopls

Run `nvim --clean -S examples/lsp.lua` from the project root. This optional lab needs Go 1.23 or later and a compatible `gopls` on PATH or in `~/go/bin`. The theme does not start a server on its own. The demo uses the two files under [examples/lsp](examples/lsp) and the Go parser from the previous lab when available.

With the cursor on `track` in `main.go`, press `K` to see its signature or `gd` to jump to `track.go`. Press Ctrl-O to return. Now put the cursor on `choose` in `choose(level)` and press `gd` again. The target is the variable declaration in `main.go`. Use `grr` for references and `:Inspect` to see the groups.

Use `:AuroraTokens` to toggle semantic highlighting for this buffer. Navigation and diagnostics remain available. To try a type error, run `:7s/track$/track(level)/` in `main.go`, move to line 8 and press `gl`. Press `u` to undo without saving.

Use `:AuroraHints` to toggle real gopls type hints for `level`, `choose` and `file` without changing the file. This lab requests `assignVariableTypes` from gopls. The theme styles `LspInlayHint` independently of `NonText`. You can customize the hint foreground via `palette.inlay`.

The demo enables semantic tokens explicitly. With gopls v0.21.1, references to named functions are cyan, definitions are bold and function-valued variables with the `signature` modifier are italic. Server versions can differ in the modifiers they report.

## Use an existing checkout

If the checkout lives at `~/src/aurora.nvim`, the following can go in `init.lua`. Adjust the path to match your machine.

```lua
vim.opt.runtimepath:prepend(vim.fn.expand("~/src/aurora.nvim"))
vim.cmd("colorscheme aurora")
```

The theme leaves line numbers, cursor line, status line layout and language-specific syntax settings to the user. If another colorscheme uses the same name, check `:filter /aurora/ scriptnames` after loading.

Add the plugin root to `runtimepath` so Neovim can find both `colors/` and `lua/`. The [entry point](colors/aurora.lua) calls [the module's load function](lua/aurora/init.lua) on every load. [Highlight rules](lua/aurora/highlights.lua) use palette roles such as `func` and `line`. When editing the Lua modules themselves, restart the clean preview to avoid cached modules.

## Measure theme loading

From this checkout, run `nvim --clean --headless -l bench/run.lua 30`. Replace `30` with the number of samples per case. Append `--json` to get raw samples in milliseconds. The benchmark requires no optional plugins.

The [driver](bench/run.lua) rotates case order and starts fresh Neovim processes. The [worker](bench/worker.lua) times the theme command during startup with `-c`. Process launch, UI rendering and the user's configuration are outside the timer. The OS file cache may be warm. For repeated loads, it discards eight warm-ups before collecting one sample per process.

Compare `First :colorscheme aurora` with the disk hit **and** miss rows. For repeated loads, compare the ordinary command with prepared styles. Both still clear the old scheme and apply all groups. The separate require, setup and paint rows time an explicit setup path. Their individual medians need not add up to the median total.

The [MessagePack prototype](bench/cache.lua) only handles Aurora's default configuration in isolated benchmark processes. It checks the recorded source files and executable, then replays saved highlight definitions. The driver verifies links and resolved styles before sampling and removes its temporary files on exit. Aurora itself keeps the built scheme in memory and does not install a disk cache.

## Test

```sh
nvim --clean --headless -l tests/smoke.lua
nvim --clean --headless -l tests/config.lua
nvim --clean --headless -l tests/customize.lua
nvim --clean --headless -l tests/ui.lua
nvim --clean --headless -l tests/integrations.lua
```

The tests above need no third-party plugins. With the checkouts used by the demos, the following tests exercise real plugin interactions, default highlights when an integration is disabled, and theme reloading. Tested with [blink.cmp v1.10.2](https://github.com/Saghen/blink.cmp/tree/v1.10.2), [gitsigns.nvim 8d82c24](https://github.com/lewis6991/gitsigns.nvim/tree/8d82c240f190fc33723d48c308ccc1ed8baad69d) and [snacks.nvim ad9ede6](https://github.com/folke/snacks.nvim/tree/ad9ede6a9cddf16cedbd31b8932d6dcdee9b716e).

```sh
nvim --clean --headless -l tests/blink.lua
nvim --clean --headless -l tests/gitsigns.lua
nvim --clean --headless -l tests/snacks.lua
```

With all four parsers and matching queries, run `nvim --clean --headless -l tests/treesitter.lua` to test the captures, color toggle and an incremental edit.

The theme and lab were tested on Neovim 0.11.6 and 0.12.1 using parsers built with 0.12.1.

The optional `nvim --clean --headless -l tests/lsp.lua` test starts a real gopls process. It checks type inference, both definition targets, type hints, semantic highlighting and diagnostics for an unsaved edit. Tested on those Neovim versions with Go 1.23.12 and gopls v0.21.1.
