return {
  {
    "LazyVim/LazyVim",
    opts = {
      colorscheme = function()
        -- Preserve the Night palette when switching from a light startup.
        require("tokyonight").styles.dark = "night"
        vim.cmd.colorscheme("tokyonight")
      end,
    },
  },
  {
    "folke/tokyonight.nvim",
    opts = {
      style = "night",
      transparent = true,
      styles = { sidebars = "transparent", floats = "transparent" },
    },
  },
  { "akinsho/bufferline.nvim", enabled = false },
  {
    "folke/snacks.nvim",
    opts = function(_, opts)
      opts.dashboard.enabled = false
      opts.terminal = { enabled = false }
      opts.scroll = { enabled = false }
      -- Picker and image loading indicators use this independently of snacks_animate.
      require("snacks.util").spinner = function()
        return "⠋"
      end
    end,
  },
  {
    "folke/noice.nvim",
    opts = {
      lsp = {
        progress = {
          format = {
            { "{progress} ", key = "progress.percentage", contents = { { "{data.progress.message} " } } },
            "({data.progress.percentage}%) ",
            { "⠋ ", hl_group = "NoiceLspProgressSpinner" },
            { "{data.progress.title} ", hl_group = "NoiceLspProgressTitle" },
            { "{data.progress.client} ", hl_group = "NoiceLspProgressClient" },
          },
        },
      },
    },
  },
  {
    "MagicDuck/grug-far.nvim",
    opts = { spinnerStates = false },
  },
  {
    "mason-org/mason.nvim",
    opts = function()
      -- Mason has no animation option; show the final help screen immediately.
      require("mason-core.ui").animation = function(animation)
        return function()
          animation[1](animation.range[2])
        end
      end
    end,
  },
}
