# tmux-nav.nvim

Seamless navigation between tmux panes and Neovim splits using the same keybindings.

## Features

- Navigate between Neovim splits and tmux panes with `<C-h>`, `<C-j>`, `<C-k>`, `<C-l>`
- Works in all modes (normal, insert, visual, select)
- Automatic fallback to tmux when at window edge

## Installation

Using [lazy.nvim](https://github.com/folke/lazy.nvim):

```lua
{
  dir = "~/Dev/tmux-nav",
  name = "tmux-nav",
  config = function()
    require("tmux-nav").setup()
  end
}
```

## Configuration

Default configuration:

```lua
require("tmux-nav").setup({
  modes = { "n", "i", "v", "x", "s" },
  keybinds = {
    { "<c-h>", "h" },
    { "<c-j>", "j" },
    { "<c-k>", "k" },
    { "<c-l>", "l" },
  },
})
```

## Requirements

- Neovim >= 0.7
- tmux (optional, but recommended)
