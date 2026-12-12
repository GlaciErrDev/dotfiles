return {
  {
    "s1n7ax/nvim-window-picker",
    name = "window-picker",
    event = "VeryLazy",
    version = "2.*",
    opts = {
      hint = "floating-big-letter",
      filter_rules = { include_current_win = true, autoselect_one = false },
    },
    keys = {
      {
        "<leader>wj",
        function()
          local win = require("window-picker").pick_window()
          if win then
            vim.api.nvim_set_current_win(win)
          end
        end,
        desc = "Pick Window",
      },
    },
  },
  {
    "iamcco/markdown-preview.nvim",
    cmd = { "MarkdownPreview", "MarkdownPreviewStop", "MarkdownPreviewToggle" },
    ft = "markdown",
    build = "cd app && npx --yes yarn install",
    init = function()
      vim.g.mkdp_filetypes = { "markdown" }
    end,
    keys = {
      {
        "<leader>mp",
        function()
          if vim.bo.filetype == "markdown" then
            vim.cmd.MarkdownPreview()
          end
        end,
        desc = "Markdown Preview",
      },
    },
  },
  {
    "NStefan002/screenkey.nvim",
    version = "*",
    lazy = false,
    config = function()
      vim.api.nvim_create_autocmd("VimEnter", {
        once = true,
        callback = function()
          require("screenkey").toggle()
        end,
      })
    end,
  },
  {
    "WhoIsSethDaniel/mason-tool-installer.nvim",
    lazy = false,
    dependencies = { "mason-org/mason.nvim" },
    opts = {
      ensure_installed = {
        "pyright",
        "gopls",
        "lua-language-server",
        "ruff",
        "stylua",
        "prettier",
        "gofumpt",
        "goimports",
        "staticcheck",
      },
      run_on_start = true,
      auto_update = false,
    },
  },
  {
    "mason-org/mason.nvim",
    opts = function(_, opts)
      -- Let mason-tool-installer own stylua, which LazyVim also ensures by default.
      opts.ensure_installed = vim.tbl_filter(function(package)
        return package ~= "stylua"
      end, opts.ensure_installed)
    end,
  },
  {
    "neovim/nvim-lspconfig",
    opts = function(_, opts)
      -- mason-tool-installer provisions Lua's default server at startup.
      opts.servers.lua_ls.mason = false
    end,
  },
}
