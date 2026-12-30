-- lua/config/options.lua
-- disable mouse
vim.opt.mouse = "" -- disable mouse

-- specify python under pyenv / ruby under rbenv
-- 版は setup/versions.env で一元管理する（setup/install.sh が同じ版を導入する）
do
  local versions = {}
  for line in io.lines(vim.fn.stdpath("config") .. "/setup/versions.env") do
    local k, v = line:match("^([%w_]+)=(%S+)")
    if k then versions[k] = v end
  end
  local function host_prog(var, root, version, exe)
    local path = ("%s/versions/%s/bin/%s"):format(root, version, exe)
    if vim.uv.fs_stat(path) then vim.g[var] = path end
  end
  host_prog("python3_host_prog", vim.env.PYENV_ROOT or vim.fn.expand("~/.pyenv"), versions.PYTHON_VERSION, "python")
  -- ruby 本体ではなく neovim-ruby-host を指定する（:help g:ruby_host_prog）
  host_prog("ruby_host_prog", vim.env.RBENV_ROOT or vim.fn.expand("~/.rbenv"), versions.RUBY_VERSION, "neovim-ruby-host")
end
-- disable perl provider
vim.g.loaded_perl_provider = 0

-- disable hererocks
--vim.opts.rocks.hererocks = false
-- suppress checkhealth luarocks error/warning
-- opts.rocks.hererocks = false
-- opts.rocks.enabled = false

---- nvim-tree.lua
-- disable netrw at the very start of your init.lua
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1
-- optionally enable 24-bit colour
vim.opt.termguicolors = true

---- <leader>キーはデフォルトのバックスラッシュのまま使用する
vim.g.mapleader = "\\"

---- 文字コード: 古い C/C++ ソースの日本語コメント（Shift_JIS / EUC-JP）を文字化けさせない
vim.opt.fileencodings = { "ucs-bom", "utf-8", "cp932", "euc-jp", "latin1" }

---- 社内プロキシ環境で localhost 宛（AsciiDoc プレビュー等）がプロキシに送られるのを防ぐ
for _, name in ipairs({ "no_proxy", "NO_PROXY" }) do
  local cur = vim.env[name] or ""
  for _, host in ipairs({ "127.0.0.1", "localhost" }) do
    if not ("," .. cur .. ","):find("," .. host .. ",", 1, true) then
      cur = cur == "" and host or (host .. "," .. cur)
    end
  end
  vim.env[name] = cur
end

---- clipboard sharing between wsl2 and windows
vim.opt.clipboard = "unnamedplus"
--vim.opt.clipboard = "unnamed"
if vim.fn.has("wsl") == 1 and vim.fn.executable("win32yank.exe") == 1 then
  vim.g.clipboard = {
    name = "win32yank-wsl",
    copy = {
      ["+"] = "win32yank.exe -i --crlf",
      ["*"] = "win32yank.exe -i --crlf",
    },
    paste = {
      ["+"] = "win32yank.exe -o --lf",
      ["*"] = "win32yank.exe -o --lf",
    },
    cache_enabled = 0,
  }
end

---- lsp/efm.lua
vim.api.nvim_create_autocmd("DiagnosticChanged", {
  callback = function()
    vim.diagnostic.setloclist({ open = false })
  end,
  desc = "診断更新時にLocationListも自動更新",
})

---- PuTTY で起動時に "+q4D73" と表示されるのを防ぐ（OSC 52 対応の問い合わせを止める）
vim.g.termfeatures = { osc52 = false }
