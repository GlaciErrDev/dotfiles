local group = vim.api.nvim_create_augroup("markdown_visible_syntax", { clear = true })

local function show_markdown_syntax(event)
  local buf = event and event.buf or vim.api.nvim_get_current_buf()
  for _, win in ipairs(vim.fn.win_findbuf(buf)) do
    vim.wo[win].conceallevel = 0
  end
end

vim.api.nvim_create_autocmd("FileType", {
  group = group,
  pattern = { "markdown", "markdown.*" },
  callback = function(event)
    show_markdown_syntax(event)
    vim.schedule(function()
      if vim.api.nvim_buf_is_valid(event.buf) then
        show_markdown_syntax(event)
      end
    end)
  end,
})

vim.api.nvim_create_autocmd({ "BufWinEnter", "WinEnter" }, {
  group = group,
  callback = function(event)
    local filetype = vim.bo[event.buf].filetype
    if filetype == "markdown" or filetype:match("^markdown%.") then
      show_markdown_syntax(event)
    end
  end,
})

vim.api.nvim_create_autocmd("User", {
  group = group,
  pattern = "LazyVimKeymaps",
  callback = function()
    for _, lhs in ipairs({ "<leader>fT", "<leader>ft", "<leader>gg", "<leader>gG" }) do
      pcall(vim.keymap.del, "n", lhs)
    end
    for _, lhs in ipairs({ "<C-/>", "<C-_>" }) do
      for _, mode in ipairs({ "n", "t" }) do
        pcall(vim.keymap.del, mode, lhs)
      end
    end
  end,
})
