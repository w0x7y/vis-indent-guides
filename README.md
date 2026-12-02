# vis-indent-guides

indent guides for [vis](https://github.com/martanne/vis), like indent-blankline.nvim: a `│` at each indent level of the lines on screen

![indent guides in a lua file](screenshots/guides.png)

on stock vis (shaded cells, no patch needed):

![indent guides on stock vis: softly shaded indent columns in a lua file](screenshots/stock.png)

- a level is `tabwidth` cells, and a tab reaches the next tab stop
- a blank line takes the smaller indent of the lines around it, so guides end with their block
- stock vis shades one cell at each level. with the patch, the glyph sits over the cell and keeps the cursor line's and the selection's background

### install

works on stock vis. drawing the `│` glyph uses `win:text_pos`, from [vis-gitsigns' patch](https://github.com/w0x7y/vis-gitsigns/blob/main/patches/text_pos.patch) (on arch, [vis-plugins-w0x7y's `pkgbuild/`](https://github.com/w0x7y/vis-plugins-w0x7y/tree/main/pkgbuild) builds it as a package).

```sh
git clone https://github.com/w0x7y/vis-indent-guides ~/.config/vis/plugins/vis-indent-guides
```

then in `visrc.lua`:

```lua
require("plugins/vis-indent-guides")
```

### config

```lua
local guides = require("plugins/vis-indent-guides")
guides.char = "│"               -- or "▏", "┆"
guides.style = "fore:#444b59"   -- default "dim"
guides.background = "#444b59"   -- stock vis: cell color (defaults to style's back/fore or #404040)
guides.opacity = 0.35           -- stock vis: 0 = invisible, 1 = solid over guides.base
guides.base = "#23272e"         -- stock vis: editor background to fade into (themes set this)
guides.scan = 100               -- how far a blank line looks for the lines around it
```

stock vis uses `guides.background` (or `guides.style`'s background/foreground, else `#404040`) faded into `guides.base` by `guides.opacity`.

### limits

wide characters count as one cell, so a long line with them can put the next line's guides one row off when it wraps

_license: [mit](./LICENSE)_
