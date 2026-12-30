-- lua/plugins/telescope.lua
return {
  "nvim-telescope/telescope.nvim",
  dependencies = {
    "nvim-lua/plenary.nvim",
    { "nvim-telescope/telescope-fzf-native.nvim", build = "make" }, -- 大きなソースでの絞り込みを高速化
  },
  config = function()
    require("telescope").setup({
      defaults = { layout_strategy = "flex", path_display = { "truncate" } },
    })
    pcall(require("telescope").load_extension, "fzf")
  end,
}
