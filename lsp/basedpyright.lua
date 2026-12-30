return {
  cmd = { "basedpyright-langserver", "--stdio" },
  filetypes = { "python" },
  root_markers = { { "pyrightconfig.json", "pyproject.toml", "setup.py", "setup.cfg", "requirements.txt" }, ".git" },
  settings = {
    basedpyright = {
      disableOrganizeImports = true, -- import 整理は ruff に任せる
      analysis = {
        typeCheckingMode = "standard", -- 既定の "recommended" は既存コードの解析には警告が多すぎる
        diagnosticMode = "openFilesOnly",
        autoSearchPaths = true,
        useLibraryCodeForTypes = true,
      },
    },
  },
  -- 解析に使う Python を決める: .venv → pyenv（.python-version を含む）の順。
  -- これにより、そのプロジェクトで入れたパッケージの中へもジャンプできる
  before_init = function(_, config)
    local root = config.root_dir or vim.fn.getcwd()
    local py = root .. "/.venv/bin/python"
    if not vim.uv.fs_stat(py) and vim.fn.executable("pyenv") == 1 then
      local r = vim.system({ "pyenv", "which", "python" }, { cwd = root, text = true }):wait(3000)
      py = r.code == 0 and vim.trim(r.stdout) or ""
    end
    if vim.uv.fs_stat(py) then
      config.settings.python = vim.tbl_extend("force", config.settings.python or {}, { pythonPath = py })
    end
  end,
}
