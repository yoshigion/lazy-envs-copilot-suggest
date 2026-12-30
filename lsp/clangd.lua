return {
  cmd = {
    "clangd",
    "--background-index",            -- プロジェクト全体を裏で索引（別ファイルの定義・参照に必須）
    "--background-index-priority=low",
    "--clang-tidy",
    "--completion-style=detailed",
    "--header-insertion=never",      -- 補完時に #include を勝手に足さない
    "--pch-storage=memory",
    "--log=error",                   -- 既定のままだと lsp.log が急速に膨らむ
    -- gcc / クロスコンパイラ固有の include パスを問い合わせる（arm-none-eabi-gcc など）
    "--query-driver=/usr/bin/*gcc*,/usr/bin/*g++*,/usr/bin/cc,/usr/bin/c++,/opt/**/bin/*gcc,/opt/**/bin/*g++",
  },
  filetypes = { "c", "cpp", "objc", "objcpp" },
  root_markers = { { "compile_commands.json", "compile_flags.txt", ".clangd" }, ".git" },
  capabilities = { offsetEncoding = { "utf-8", "utf-16" } },
  on_attach = function(_, buf)
    vim.keymap.set("n", "<leader>h", function()
      local client = vim.lsp.get_clients({ bufnr = buf, name = "clangd" })[1]
      if not client then return end
      client:request("textDocument/switchSourceHeader", vim.lsp.util.make_text_document_params(buf), function(err, uri)
        if err or not uri or uri == "" then return vim.notify("対応するヘッダ/ソースが見つかりません") end
        vim.cmd.edit(vim.fn.fnameescape(vim.uri_to_fname(uri)))
      end, buf)
    end, { buffer = buf, desc = "ヘッダ ⇔ ソース切替" })
  end,
}
