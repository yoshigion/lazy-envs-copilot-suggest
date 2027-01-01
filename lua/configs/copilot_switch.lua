-- lua/configs/copilot_switch.lua
-- GitHub Copilot の一時停止。~/.bashrc に export NVIM_COPILOT=off と書くと、補完・チャット・エージェントを
-- 読み込まない。その行を消して端末を開き直すと元に戻る。setup/install.sh と test/run.sh も同じ変数に従う。
local M = {}

M.enabled = vim.env.NVIM_COPILOT ~= "off"

---止めている間は、キーの動作を「停止中」の通知に置き換える
function M.when_enabled(action)
  if M.enabled then return action end
  return function() vim.notify("GitHub Copilot は停止中です（NVIM_COPILOT=off）", vim.log.levels.WARN) end
end

return M
