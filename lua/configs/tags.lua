-- ctags の自動生成。LSP が答えられないときの「2段目」として使う。
-- タグファイルはプロジェクト内に置かず ~/.cache/<nvim>/tags/ に集約する。
local M = {}

local LANGS = "C,C++,Python,Rust,Ruby,Lua,Sh,Make,Asciidoc,Markdown"
local MIN_INTERVAL = 30 -- 秒。保存のたびに走らせないための間隔
local state = {} -- root -> { running, last, dirty }

---@return string|nil root
function M.root(bufnr)
  bufnr = bufnr or 0
  if vim.bo[bufnr].buftype ~= "" then return nil end
  local name = vim.api.nvim_buf_get_name(bufnr)
  if name == "" then return nil end
  local root = vim.fs.root(bufnr, { { ".git", ".hg", "compile_commands.json" }, "Cargo.toml", "pyproject.toml", "Gemfile" })
  -- $HOME 自体を git 管理している場合に、ホーム全体を索引しない
  if not root or vim.fs.normalize(root) == vim.fs.normalize(vim.env.HOME or "~") then return nil end
  return vim.fs.normalize(root)
end

function M.path(root)
  local dir = vim.fn.stdpath("cache") .. "/tags"
  return dir .. "/" .. root:gsub("[/%s,;%%]", "+") .. ".tags"
end

function M.generate(root, on_done)
  if vim.fn.executable("ctags") ~= 1 then
    if on_done then on_done(false, "ctags が見つかりません") end
    return
  end
  local st = state[root] or {}
  state[root] = st
  if st.running then
    st.dirty = true
    return
  end
  st.running, st.dirty = true, false

  local out = M.path(root)
  local tmp = out .. ".tmp." .. vim.uv.os_getpid()
  vim.fn.mkdir(vim.fs.dirname(out), "p")

  local opts = table.concat({
    "--languages=" .. LANGS,
    "--fields=+nlKS",
    "--sort=yes",
    "--tag-relative=never",
    "-f " .. vim.fn.shellescape(tmp),
  }, " ")
  -- git 管理下なら .gitignore を尊重。サブモジュールも含める。絶対パスで記録する。
  local script
  if vim.uv.fs_stat(root .. "/.git") then
    script = "{ git -c core.quotepath=off ls-files --cached --recurse-submodules; "
      .. "git -c core.quotepath=off ls-files --others --exclude-standard; } | sort -u "
      .. '| while IFS= read -r f; do [ -f "$f" ] && printf "%s/%s\\n" "$PWD" "$f"; done '
      .. "| nice ctags " .. opts .. " -L -"
  else
    script = "nice ctags " .. opts .. ' --exclude=.git --exclude=target --exclude=node_modules --exclude=.venv -R "$PWD"'
  end

  vim.system({ "bash", "-c", script }, { cwd = root, text = true }, function(res)
    vim.schedule(function()
      st.running, st.last = false, os.time()
      local ok = res.code == 0 and vim.uv.fs_stat(tmp) ~= nil
      if ok then
        vim.uv.fs_rename(tmp, out)
      else
        vim.uv.fs_unlink(tmp)
      end
      if on_done then on_done(ok, res.stderr) end
      if st.dirty then
        vim.defer_fn(function() M.generate(root) end, MIN_INTERVAL * 1000)
      end
    end)
  end)
end

function M.attach(bufnr)
  local root = M.root(bufnr)
  if not root then return end
  local path = M.path(root)
  vim.bo[bufnr].tags = path:gsub(" ", "\\ ") .. ",./tags;,tags"
  if not vim.uv.fs_stat(path) and not (state[root] and state[root].running) then
    M.generate(root)
  end
end

function M.setup()
  local group = vim.api.nvim_create_augroup("devenv_tags", {})
  vim.api.nvim_create_autocmd({ "BufReadPost", "BufNewFile" }, {
    group = group,
    callback = function(ev) M.attach(ev.buf) end,
  })
  vim.api.nvim_create_autocmd("BufWritePost", {
    group = group,
    callback = function(ev)
      local root = M.root(ev.buf)
      if not root then return end
      local st = state[root] or {}
      if not st.last or os.time() - st.last >= MIN_INTERVAL then M.generate(root) end
    end,
  })
  vim.api.nvim_create_user_command("TagsUpdate", function()
    local root = M.root(0) or vim.fs.normalize(vim.fn.getcwd())
    vim.notify("ctags 生成中: " .. root)
    M.generate(root, function(ok, err)
      vim.notify(ok and ("ctags 完了: " .. root) or ("ctags 失敗: " .. (err or "")), ok and vim.log.levels.INFO or vim.log.levels.ERROR)
    end)
  end, { desc = "現在のプロジェクトの ctags を作り直す" })
end

return M
