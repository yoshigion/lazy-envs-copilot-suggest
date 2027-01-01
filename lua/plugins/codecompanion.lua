-- lua/plugins/codecompanion.lua
-- チャット・インライン編集・エージェント。すべて GitHub Copilot を使う。
--   copilot     : Copilot Chat の API。:Copilot auth のサインインを共有する
--   copilot_acp : Copilot CLI（エージェント）。copilot login のサインインを使う
-- キーは lua/configs/keymaps.lua、エージェントの操作は lua/configs/agent.lua。
return {
  "olimorris/codecompanion.nvim",
  cond = require("configs.copilot_switch").enabled,
  dependencies = {
    { "nvim-lua/plenary.nvim" },
    { "nvim-treesitter/nvim-treesitter" },
  },
  config = function()
    require("configs.copilot_host").patch_codecompanion() -- 会社の GitHub（ghe.com）を使う場合
    require("codecompanion").setup({
      adapters = {
        acp = {
          extend = {
            copilot_acp = {
              parameters = {
                clientCapabilities = {
                  -- 人が操作する画面だと伝える（伝えないと自動処理として扱われる。copilot help acp）
                  _meta = { ["github.com/copilot"] = { interactive = true } },
                },
              },
            },
          },
        },
      },
      interactions = {
        -- モデルは既定の auto（組織で許可されたものから自動で選ばれる）。
        -- 固定する場合は adapter = { name = "copilot", model = "..." } と書く。
        -- （adapter と並べて model を書いても使われない）
        chat = { adapter = "copilot" },
        inline = { adapter = "copilot" },
        -- Copilot CLI を端末の画面のまま使う場合（<leader>al）
        cli = {
          agent = "copilot",
          opts = { auto_insert = true }, -- 画面に入ったら、すぐ入力できるようにする
          agents = {
            copilot = {
              cmd = "copilot",
              args = {},
              resume_args = { "--continue" },
              description = "Copilot CLI",
            },
          },
        },
        shared = {
          keymaps = {
            accept_change = { modes = { n = "<leader>ay" } },
            reject_change = { modes = { n = "<leader>an" } },
          },
        },
      },
      display = {
        diff = { threshold_for_chat = 0 }, -- 小さな変更案も、差分の画面で開く
        cli = { window = { position = "right" } },
      },
    })

    -- 指示を挿入モードのまま送ると、編集画面も挿入モードになり、採用・却下のキーが文字として入ってしまう
    vim.api.nvim_create_autocmd("User", {
      pattern = "CodeCompanionInlineStarted",
      group = vim.api.nvim_create_augroup("InlineStopInsert", { clear = true }),
      callback = vim.schedule_wrap(function() vim.cmd.stopinsert() end),
    })
  end,
}
