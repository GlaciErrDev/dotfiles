local map = vim.keymap.set

map("i", "kj", "<Esc>", { desc = "Leave Insert Mode" })
map("n", "J", function()
  local cursor = vim.api.nvim_win_get_cursor(0)
  local count = vim.v.count > 0 and tostring(vim.v.count) or ""
  vim.cmd.normal({ args = { count .. "J" }, bang = true })
  vim.api.nvim_win_set_cursor(0, cursor)
end, { desc = "Join Lines and Keep Cursor" })
map("x", "p", '"_dP', { desc = "Paste Without Replacing Register" })

map("n", "n", "nzzzv", { desc = "Next Search Result" })
map("n", "N", "Nzzzv", { desc = "Previous Search Result" })
map("n", "<C-o>", "<C-o>zz", { desc = "Older Jump" })
map("n", "<C-i>", "<C-i>zz", { desc = "Newer Jump" })
map("n", "<C-d>", "<C-d>zz", { desc = "Scroll Down" })
map("n", "<C-u>", "<C-u>zz", { desc = "Scroll Up" })
map("n", "u", "uzz", { desc = "Undo" })
map("n", "<C-r>", "<C-r>zz", { desc = "Redo" })

map("n", "<C-s>", "<cmd>wall<cr>", { desc = "Save All Buffers" })
map("n", "<leader>qq", require("config.save").quit, { desc = "Save Existing Files and Quit" })
map("n", "<leader>xx", function()
  local path = vim.api.nvim_buf_get_name(0)
  if path == "" then
    vim.notify("The current buffer has no file", vim.log.levels.ERROR)
    return
  end
  local result = vim.system({ "chmod", "+x", path }, { text = true }):wait()
  if result.code ~= 0 then
    vim.notify(result.stderr, vim.log.levels.ERROR, { title = "Make executable" })
  end
end, { desc = "Make File Executable" })
