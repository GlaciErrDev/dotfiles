-- Disable LazyVim's relative-number default while keeping absolute numbers.
vim.opt.number = true
vim.opt.relativenumber = false

vim.g.snacks_animate = false

vim.g.dotfiles_winbar_hostname = vim.uv.os_gethostname()
vim.g.dotfiles_winbar_buffer_count = #vim.fn.getbufinfo({ buflisted = 1 })
vim.o.winbar = "%m (%{g:dotfiles_winbar_buffer_count}) "
  .. "%<%{empty(bufname('%')) ? '[No Name]' : fnamemodify(bufname('%'), ':p:~')}"
  .. "%=%{g:dotfiles_winbar_hostname} "

local winbar_group = vim.api.nvim_create_augroup("dotfiles_winbar", { clear = true })
local winbar_update_pending = false
local function update_winbar_count()
  if winbar_update_pending then
    return
  end
  winbar_update_pending = true
  vim.schedule(function()
    winbar_update_pending = false
    local count = #vim.fn.getbufinfo({ buflisted = 1 })
    if count ~= vim.g.dotfiles_winbar_buffer_count then
      vim.g.dotfiles_winbar_buffer_count = count
      vim.cmd("redrawstatus!")
    end
  end)
end

vim.api.nvim_create_autocmd({ "BufAdd", "BufDelete", "VimEnter" }, {
  group = winbar_group,
  callback = update_winbar_count,
})
vim.api.nvim_create_autocmd("OptionSet", {
  group = winbar_group,
  pattern = "buflisted",
  callback = update_winbar_count,
})
