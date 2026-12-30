-- lua/configs-setup.lua
-- 基本設定をまとめて読み込む
require("configs.options")
require("configs.tags").setup() -- ctags の自動生成
require("configs.jump").setup() -- 定義ジャンプ（LSP → ctags → ripgrep）
require("configs.lsp").setup()  -- lsp/*.lua の有効化
require("configs.keymaps")
require("configs.autocmds")
