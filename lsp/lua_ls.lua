-- lsp/lua_ls.lua
return {
  cmd = { "lua-language-server" }, -- nvim-lspconfig を使わない構成では必須
  filetypes = { "lua" },
  root_markers = { { ".luarc.json", ".luarc.jsonc", ".stylua.toml", "stylua.toml" }, ".git" },
  settings = {
    Lua = {
      diagnostics = {
        globals = { "vim" },
      },
      telemetry = { enable = false },
      workspace = { checkThirdParty = false },
    },
  },
}
