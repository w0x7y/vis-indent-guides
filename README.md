# vis-indent-guides

indent guides for [vis](https://github.com/martanne/vis), like indent-blankline.nvim: a `│` at each indent level of the lines on screen

```lua
for i = 1, n do
│ if i % 2 == 0 then
│ │ print(i)
│ end
end
```

- a level is `tabwidth` cells, and a tab reaches the next tab stop
- a blank line takes the smaller indent of the lines around it, so guides end with their block
- drawn over the cells, keeping the cursor line's and the selection's background

### install

needs a vis with `win:text_pos`, from [vis-gitsigns' patch](https://github.com/w0x7y/vis-gitsigns/blob/main/patches/text_pos.patch) (on arch, [vis-plugins' `pkgbuild/`](https://github.com/w0x7y/vis-plugins/tree/main/pkgbuild) builds it as a package). on stock vis it draws nothing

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
guides.scan = 100               -- how far a blank line looks for the lines around it
```

### limits

wide characters count as one cell, so a long line with them can put the next line's guides one row off when it wraps

_license: [mit](./LICENSE)_
