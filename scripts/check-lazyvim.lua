local ok, result = pcall(function()
  local config = require("lazy.core.config")
  local plugin = require("lazy.core.plugin")
  local failures = {}

  if not config.plugins.LazyVim then
    error("LazyVim is not configured; run make install-dotfiles first")
  end

  for name, spec in pairs(config.plugins) do
    if not spec._.installed or spec._.build or plugin.has_errors(spec) then
      failures[#failures + 1] = name
    end
  end
  for _, notice in ipairs(config.spec.notifs) do
    if notice.level >= vim.log.levels.ERROR then
      failures[#failures + 1] = notice.msg
    end
  end

  if #failures > 0 then
    table.sort(failures)
    error("LazyVim plugin installation failed: " .. table.concat(failures, ", "))
  end
  return vim.tbl_count(config.plugins)
end)

if not ok then
  vim.api.nvim_err_writeln(tostring(result))
  vim.cmd("cquit 1")
end
print("LazyVim is ready (" .. result .. " plugins installed)")
