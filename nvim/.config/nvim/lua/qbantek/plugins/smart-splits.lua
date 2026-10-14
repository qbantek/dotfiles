return {
  "mrjones2014/smart-splits.nvim",
  lazy = false,
  dependencies = {
    {
      "smart-splits-nvim/backend-wezterm",
      main = "smart-splits-backend-wezterm",
      opts = {},
    },
  },
  config = function()
    local smart_splits = require("smart-splits")
    smart_splits.setup({
      mux = {
        backend = "smart-splits-backend-wezterm",
      },
      resize = {
        amount = 5,
      },
    })
    local keymap = vim.keymap
    -- moving between splits
    keymap.set("n", "<C-h>", smart_splits.move_cursor_left)
    keymap.set("n", "<C-j>", smart_splits.move_cursor_down)
    keymap.set("n", "<C-k>", smart_splits.move_cursor_up)
    keymap.set("n", "<C-l>", smart_splits.move_cursor_right)
    -- resize splits
    keymap.set("n", "<A-h>", smart_splits.resize_left)
    keymap.set("n", "<A-j>", smart_splits.resize_down)
    keymap.set("n", "<A-k>", smart_splits.resize_up)
    keymap.set("n", "<A-l>", smart_splits.resize_right)
  end,
}
