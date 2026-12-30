-- AsciiDoc 用ジャンプ: include:: / image:: / xref: / <<id>> の上で gd
local M = {}

---カーソルを含むパターンを探す
local function under_cursor(line, col, pat)
  local init = 1
  while true do
    local s, e, a, b = line:find(pat, init)
    if not s then return nil end
    if col >= s and col <= e then return a, b end
    init = e + 1
  end
end

---{attr} をバッファ内の ":attr: value" で展開
local function expand(s, lines)
  local attrs = {}
  for _, l in ipairs(lines) do
    local k, v = l:match("^:([%w_-]+):%s*(.-)%s*$")
    if k then attrs[k] = v end
  end
  for _ = 1, 5 do
    local n
    s, n = s:gsub("{([%w_-]+)}", function(k) return attrs[k] end)
    if n == 0 then break end
  end
  return s
end

---見出しから Asciidoctor の自動 ID（既定: 先頭 _、区切り _）を作る
local function auto_id(title)
  local s = vim.fn.tolower(title):gsub("[^%w_%.%- \128-\255]", "")
  return ("_" .. s:gsub("[%s%.%-]+", "_")):gsub("_+", "_"):gsub("_$", "")
end

local function find_anchor(lines, id)
  local q = vim.pesc(id)
  for i, l in ipairs(lines) do
    if l:find("%[%[" .. q .. "[%],]") or l:find("%[#" .. q .. "[%],%.%%]") or l:find("%[id=[\"']?" .. q .. "[\"'%],]")
      or l:find("anchor:" .. q .. "%[") then
      return i
    end
  end
  for i, l in ipairs(lines) do
    local title = l:match("^=+%s+(.-)%s*$")
    if title and (auto_id(title) == id or title == id) then return i end
  end
end

local function go(file, lnum, name)
  local pos = vim.fn.getcurpos()
  pos[1] = vim.api.nvim_get_current_buf()
  vim.cmd("normal! m'")
  vim.fn.settagstack(0, { items = { { tagname = name, from = pos } } }, "t")
  if file then vim.cmd.edit(vim.fn.fnameescape(file)) end
  if lnum then vim.api.nvim_win_set_cursor(0, { lnum, 0 }) end
  vim.cmd("normal! zv")
end

---@return boolean handled
function M.jump()
  local line, col = vim.api.nvim_get_current_line(), vim.fn.col(".")
  local lines = vim.api.nvim_buf_get_lines(0, 0, -1, false)
  local dir = vim.fs.dirname(vim.api.nvim_buf_get_name(0))

  local target = under_cursor(line, col, "include::([^%[]+)%[") or under_cursor(line, col, "image::?([^%[]+)%[")
  if target then
    local path = vim.fs.normalize(dir .. "/" .. expand(target, lines))
    if vim.uv.fs_stat(path) then
      go(path, nil, target)
    else
      vim.notify("ファイルがありません: " .. path, vim.log.levels.WARN)
    end
    return true
  end

  local ref = under_cursor(line, col, "<<([^,>]+)[^>]*>>") or under_cursor(line, col, "xref:([^%[]+)%[")
  if not ref then return false end
  ref = expand(ref, lines)
  local file, id = ref:match("^(.-)#(.*)$")
  if not file then
    if ref:match("%.adoc$") then file, id = ref, "" else file, id = "", ref end
  end

  if file ~= "" then
    if not file:match("%.%w+$") then file = file .. ".adoc" end
    local path = vim.fs.normalize(dir .. "/" .. file)
    if not vim.uv.fs_stat(path) then
      vim.notify("ファイルがありません: " .. path, vim.log.levels.WARN)
      return true
    end
    go(path, id ~= "" and find_anchor(vim.fn.readfile(path), id) or 1, ref)
    return true
  end

  local l = find_anchor(lines, id)
  if l then
    go(nil, l, id)
    return true
  end
  -- 同じ文書にない → include で束ねた別ファイルを探す
  local root = require("configs.tags").root(0) or dir
  local res = vim.system({ "rg", "--files", "-g", "*.adoc", "-g", "*.asciidoc", root }, { text = true }):wait()
  for f in vim.gsplit(res.stdout or "", "\n", { trimempty = true }) do
    local n = find_anchor(vim.fn.readfile(f), id)
    if n then
      go(f, n, id)
      return true
    end
  end
  vim.notify("アンカーが見つかりません: " .. id, vim.log.levels.WARN)
  return true
end

M._auto_id = auto_id
return M
