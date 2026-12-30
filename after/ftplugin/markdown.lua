-- Neovim 標準の ftplugin/markdown.vim がインデントを 4 に設定し直すため、
-- ftplugin/ ではなく after/ftplugin/ で上書きする
vim.opt_local.expandtab = true
vim.opt_local.tabstop = 2
vim.opt_local.shiftwidth = 2
vim.opt_local.softtabstop = 2
vim.opt_local.linebreak = true
vim.keymap.set("n", "<leader>ap", "<cmd>RenderMarkdown toggle<cr>", { buffer = 0, silent = true, desc = "装飾表示の切替" })
