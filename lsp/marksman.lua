-- Markdown: 見出し・[[リンク]]・[text](file.md#見出し) の補完とジャンプ
return {
  cmd = { "marksman", "server" },
  filetypes = { "markdown" },
  root_markers = { ".marksman.toml", ".git" },
  flags = { allow_incremental_sync = false }, -- 日本語編集時の同期エラー対策（lsp/efm.lua と同じ）
}
