return {
  cmd = { "ruby-lsp" },
  filetypes = { "ruby", "eruby" },
  root_markers = { { "Gemfile", "Rakefile" }, ".git" },
  init_options = { formatter = "auto" }, -- rubocop / syntax_tree があれば使う
}
