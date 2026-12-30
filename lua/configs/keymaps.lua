-- lua/config/keymaps.lua
local map = vim.keymap.set
local opts = { noremap = true, silent = true }

---- nvim-tree.lua
-- Ctrl-e to toggle nvim-tree
map("n", "<C-e>", ":NvimTreeToggle<CR>", opts)

---- telescope.lua
map("n", "<leader>ff", ":Telescope find_files<CR>", opts)
map("n", "<leader>fg", ":Telescope live_grep<CR>", opts)

map("n", "<leader>fw", ":Telescope grep_string word_match=-w<CR>", { silent = true, desc = "カーソル下の単語を全文検索" })
map("n", "<leader>fb", ":Telescope buffers sort_mru=true<CR>", { silent = true, desc = "開いているファイル" })
map("n", "<leader>fr", ":Telescope resume<CR>", { silent = true, desc = "直前の検索を再表示" })
map("n", "<leader>fk", ":Telescope keymaps<CR>", { silent = true, desc = "キー割り当てを検索" })

---- 定義ジャンプ・コードリーディング（configs/jump.lua。LSP 固有のキーは configs/lsp.lua）
local jump = require("configs.jump")
map("n", "gd", jump.definition, { desc = "定義へジャンプ" })
map("n", "<C-]>", function()
  if vim.bo.buftype ~= "" then -- :help などは標準動作のまま
    return vim.cmd("normal! \29")
  end
  jump.definition()
end, { desc = "定義へジャンプ" })
map("n", "grr", jump.references, { desc = "参照の一覧" })
map("n", "<leader>p", jump.peek, { desc = "定義を覗く（移動しない）" })
map("n", "<leader>i", "<cmd>JumpInfo<cr>", { desc = "ジャンプできない原因を診断" })

-- CodeCompanion (<leader>a = AI prefix で統一。Claude Code は plugins/claudecode.lua)
map({ "n", "v" }, "<leader>aa", "<cmd>CodeCompanionChat<cr>",        { desc = "[AI] Chat を開く" })
map({ "n", "v" }, "<leader>at", "<cmd>CodeCompanionChat Toggle<cr>", { desc = "[AI] Chat トグル" })
map("n",          "<leader>ai", "<cmd>CodeCompanion<cr>",            { desc = "[AI] インライン編集" })
map("v",          "<leader>ai", ":CodeCompanion<cr>",                { desc = "[AI] 選択範囲をインライン編集" })
map({ "n", "v" }, "<leader>as", "<cmd>CodeCompanionChat Add<cr>",    { desc = "[AI] 選択をチャットへ" })

-- diagnostic keymaps
map("n", "]d", function()
  vim.diagnostic.jump({ count = 1, float = true })
end, { desc = "次の診断へジャンプしてフロート表示" })
map("n", "[d", function()
  vim.diagnostic.jump({ count = -1, float = true })
end, { desc = "前の診断へジャンプしてフロート表示" })
