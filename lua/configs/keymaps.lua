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

-- AI（<leader>a で統一。すべて GitHub Copilot を使う）
local when_enabled = require("configs.copilot_switch").when_enabled
local function map_ai(mode, lhs, rhs, o) map(mode, lhs, when_enabled(rhs), o) end
-- CodeCompanion
map_ai({ "n", "v" }, "<leader>aa", "<cmd>CodeCompanionChat<cr>",        { desc = "[AI] Chat を開く" })
map_ai({ "n", "v" }, "<leader>at", "<cmd>CodeCompanionChat Toggle<cr>", { desc = "[AI] Chat トグル" })
map_ai("n",          "<leader>ai", "<cmd>CodeCompanion<cr>",            { desc = "[AI] インライン編集" })
map_ai("v",          "<leader>ai", ":CodeCompanion<cr>",                { desc = "[AI] 選択範囲をインライン編集" })
map_ai({ "n", "v" }, "<leader>as", "<cmd>CodeCompanionChat Add<cr>",    { desc = "[AI] 選択をチャットへ" })
-- Copilot エージェント（configs/agent.lua）。差分とエージェントの画面での ay・an は plugins/codecompanion.lua
local agent = require("configs.agent")
map_ai("n", "<leader>ac", agent.toggle,                                   { desc = "[Copilot] 開閉" })
map_ai("n", "<leader>af", agent.focus,                                    { desc = "[Copilot] フォーカス" })
map_ai("n", "<leader>aC", function() agent.resume(true) end,              { desc = "[Copilot] 直前の会話を継続" })
map_ai("n", "<leader>ar", function() agent.resume() end,                  { desc = "[Copilot] 過去の会話を選んで再開" })
map_ai("n", "<leader>ab", function() agent.send_file() end,               { desc = "[Copilot] このファイルを渡す" })
map_ai("x", "<leader>av", agent.send_selection,                           { desc = "[Copilot] 選択範囲を渡す" })
map_ai("n", "<leader>ay", function() agent.decide(true) end,              { desc = "[Copilot] 変更案を採用" })
map_ai("n", "<leader>an", function() agent.decide(false) end,             { desc = "[Copilot] 変更案を却下" })
map_ai("n", "<leader>ad", "<cmd>CodeCompanionCodeReview<cr>",             { desc = "[Copilot] 変更をまとめて確認" })
map_ai("n", "<leader>al", function() require("codecompanion").toggle_cli() end, { desc = "[Copilot] CLI を端末の画面で開閉" })

-- diagnostic keymaps
map("n", "]d", function()
  vim.diagnostic.jump({ count = 1, float = true })
end, { desc = "次の診断へジャンプしてフロート表示" })
map("n", "[d", function()
  vim.diagnostic.jump({ count = -1, float = true })
end, { desc = "前の診断へジャンプしてフロート表示" })
