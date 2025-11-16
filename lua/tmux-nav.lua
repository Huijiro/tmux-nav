local M = {}

---@alias Direction "h" | "j" | "k" | "l"

---Navigate between Neovim windows and tmux panes
---@param direction Direction
local function tmux_navigate(direction)
  local vim_direction = ({ h = "h", j = "j", k = "k", l = "l" })[direction]
  local tmux_direction = ({ h = "L", j = "D", k = "U", l = "R" })[direction]

  local current_win = vim.fn.winnr()
  vim.cmd("wincmd " .. vim_direction)

  if current_win == vim.fn.winnr() and vim.env.TMUX then
    vim.fn.system("tmux select-pane -" .. tmux_direction)
  end
end

---Resize Neovim windows and tmux panes
---@param direction Direction
---@param amount number
local function tmux_resize(direction, amount)
  local vim_resize = ({ h = "-", j = "-", k = "+", l = "+" })[direction]
  local vim_axis = ({ h = "vertical", j = "", k = "", l = "vertical" })[direction]
  local tmux_direction = ({ h = "L", j = "D", k = "U", l = "R" })[direction]
  local vim_direction = ({ h = "h", j = "j", k = "k", l = "l" })[direction]

  local current_win = vim.fn.winnr()
  vim.cmd("wincmd " .. vim_direction)
  local at_edge = current_win == vim.fn.winnr()
  
  if not at_edge then
    vim.cmd("wincmd " .. ({ h = "l", j = "k", k = "j", l = "h" })[direction])
  end

  local resize_cmd = (vim_axis ~= "" and vim_axis .. " resize " or "resize ") .. vim_resize .. amount
  vim.cmd(resize_cmd)

  if at_edge and vim.env.TMUX then
    vim.fn.system("tmux resize-pane -" .. tmux_direction .. " " .. amount)
  end
end

---@class Keybind
---@field [1] string Keymap
---@field [2] Direction Direction

---@class SwitchWindowConfig
---@field enabled? boolean Enable window switching (default: true)
---@field modes? string[] Vim modes (default: { "n", "i", "v", "x", "s" })
---@field keybinds? Keybind[] Keybindings for navigation

---@class ResizeConfig
---@field enabled? boolean Enable window resizing (default: false)
---@field modes? string[] Vim modes (default: { "n" })
---@field amount? number Resize amount (default: 2)
---@field keybinds? Keybind[] Keybindings for resizing

---@class TmuxNavConfig
---@field switch_window? SwitchWindowConfig
---@field resize? ResizeConfig

---Setup tmux navigation
---@param opts? TmuxNavConfig
function M.setup(opts)
  opts = opts or {}
  
  if opts.switch_window == nil or opts.switch_window.enabled ~= false then
    local switch_opts = opts.switch_window or {}
    local modes = switch_opts.modes or { "n", "i", "v", "x", "s" }
    local keybinds = switch_opts.keybinds or {
      { "<c-h>", "h" },
      { "<c-j>", "j" },
      { "<c-k>", "k" },
      { "<c-l>", "l" },
    }
    
    for _, keybind in ipairs(keybinds) do
      vim.keymap.set(modes, keybind[1], function() tmux_navigate(keybind[2]) end, { silent = true })
    end
  end

  if opts.resize and opts.resize.enabled then
    local resize_modes = opts.resize.modes or { "n" }
    local resize_amount = opts.resize.amount or 2
    local resize_keybinds = opts.resize.keybinds or {
      { "<m-h>", "h" },
      { "<m-j>", "j" },
      { "<m-k>", "k" },
      { "<m-l>", "l" },
    }

    for _, keybind in ipairs(resize_keybinds) do
      vim.keymap.set(resize_modes, keybind[1], function() tmux_resize(keybind[2], resize_amount) end, { silent = true })
    end
  end
end

return M
