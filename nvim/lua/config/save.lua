local M = {}
local snapshots = {}

local function file_state(path)
  local stat = vim.uv.fs_stat(path)
  if not stat then
    return nil
  end
  return {
    dev = stat.dev,
    ino = stat.ino,
    mode = stat.mode,
    size = stat.size,
    mtime = stat.mtime,
    ctime = stat.ctime,
  }
end

function M.setup()
  local group = vim.api.nvim_create_augroup("SaveAndQuit", { clear = true })
  vim.api.nvim_create_autocmd({ "BufReadPost", "BufWritePost" }, {
    group = group,
    callback = function(event)
      local path = vim.api.nvim_buf_get_name(event.buf)
      local state = path ~= "" and file_state(path) or nil
      snapshots[event.buf] = state and { path = path, state = state } or nil
    end,
  })
  vim.api.nvim_create_autocmd("BufWipeout", {
    group = group,
    callback = function(event)
      snapshots[event.buf] = nil
    end,
  })
end

local function is_file_buffer(buf)
  return vim.api.nvim_buf_is_loaded(buf) and vim.bo[buf].buflisted and vim.bo[buf].buftype == ""
end

local function unchanged(buf)
  local path = vim.api.nvim_buf_get_name(buf)
  local snapshot = snapshots[buf]
  if snapshot and snapshot.path == path then
    if not vim.deep_equal(snapshot.state, file_state(path)) then
      return false, path .. " changed outside Neovim"
    end
  elseif path ~= "" and vim.bo[buf].modified and file_state(path) then
    return false, path .. " was not read by this session"
  end
  return true
end

function M.quit()
  local buffers = vim.api.nvim_list_bufs()
  for _, buf in ipairs(buffers) do
    if is_file_buffer(buf) then
      local ok, err = unchanged(buf)
      if not ok then
        vim.notify("Not quitting: " .. err, vim.log.levels.ERROR)
        return
      end
    end
  end

  for _, buf in ipairs(buffers) do
    local snapshot = snapshots[buf]
    if is_file_buffer(buf) and vim.bo[buf].modified and snapshot and snapshot.path == vim.api.nvim_buf_get_name(buf) then
      local current, err = unchanged(buf)
      if not current then
        vim.notify("Not quitting: " .. err, vim.log.levels.ERROR)
        return
      end
      local ok, result = pcall(vim.api.nvim_buf_call, buf, function()
        vim.cmd.update()
      end)
      if not ok or vim.bo[buf].modified then
        vim.notify("Not quitting: " .. (ok and "buffer remains modified" or tostring(result)), vim.log.levels.ERROR)
        return
      end
    end
  end

  vim.cmd("qa!")
end

return M
