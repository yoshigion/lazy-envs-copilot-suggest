-- lua/plugins/cmp.lua
return {
  "hrsh7th/nvim-cmp",
  event = "InsertEnter",
  dependencies = {
    -- LSP
    { "hrsh7th/cmp-nvim-lsp" },
    -- Buffer/Vim-builtin functionality
    { "hrsh7th/cmp-buffer" },  -- buffer
    -- Filesystem paths
    { "hrsh7th/cmp-path" },
    -- Command line
    { "hrsh7th/cmp-cmdline" },
    -- Snippets
    { "L3MON4D3/LuaSnip" },  -- luasnip
    -- For luasnip users.
    { "saadparwaiz1/cmp_luasnip" },
    { "rafamadriz/friendly-snippets" },
    { "nvim-lua/plenary.nvim" },
  },
  config = function()
    local cmp = require("cmp")
    local luasnip = require("luasnip")
    require("luasnip.loaders.from_vscode").lazy_load()

    local copilot_enabled = require("configs.copilot_switch").enabled
    -- Copilot の候補（薄い文字）を隠す / 戻す
    local function hide_copilot(hidden)
      vim.b.copilot_suggestion_hidden = hidden
      require("copilot.suggestion").update_preview()
    end

    cmp.setup({
      snippet = {
        expand = function(args)
          luasnip.lsp_expand(args.body)
        end,
      },
      mapping = cmp.mapping.preset.insert({
        ["<CR>"] = cmp.mapping.confirm({ select = true }),
        ["<Tab>"] = cmp.mapping(function(fallback)
          if cmp.visible() then
            cmp.select_next_item()
          elseif luasnip.expand_or_jumpable() then
            luasnip.expand_or_jump()
          else
            fallback()
          end
        end, { "i", "s" }),
        ["<S-Tab>"] = cmp.mapping(function(fallback)
          if cmp.visible() then
            cmp.select_prev_item()
          elseif luasnip.jumpable(-1) then
            luasnip.jump(-1)
          else
            fallback()
          end
        end, { "i", "s" }),
        ["<C-b>"] = cmp.mapping.scroll_docs(-4),
        ["<C-f>"] = cmp.mapping.scroll_docs(4),
        ["<C-Space>"] = cmp.mapping.complete(),
        ["<C-e>"] = cmp.mapping.abort(),
        -- Copilot の候補（薄い文字）を採用する。出ていなければ呼び出す。Copilot を止めている間は通常の補完を開く
        ["<C-j>"] = cmp.mapping(function()
          if not copilot_enabled then return cmp.complete() end
          local copilot = require("copilot.suggestion")
          if copilot.is_visible() then return copilot.accept() end
          cmp.close()
          hide_copilot(false)
          if not copilot.is_visible() then copilot.next() end
        end, { "i" }),
      }),
      -- lazydev（vim.* API。Lua のみ）だけは他より先のグループに置く
      sources = vim.list_extend({ { name = "lazydev", group_index = 0 } }, cmp.config.sources({
        { name = "nvim_lsp" },
        { name = "luasnip" }, -- For luasnip users.
        { name = "buffer" },
        { name = "path" },
      })),
    })

    -- 補完メニューと Copilot の候補が重ならないよう、メニューが開いている間は候補を隠す
    if copilot_enabled then
      cmp.event:on("menu_opened", function() hide_copilot(true) end)
      cmp.event:on("menu_closed", function() hide_copilot(false) end)
    end
  end,
}
