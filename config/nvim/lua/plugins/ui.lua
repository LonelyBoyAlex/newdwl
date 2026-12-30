local function enable_transparency()
  local groups = {
    "Normal", "NormalNC", "NormalFloat",
    "FloatBorder",
    "SignColumn", "EndOfBuffer",
    "WinSeparator", "VertSplit",
    "NeoTreeNormal", "NeoTreeNormalNC", "NeoTreeEndOfBuffer",
    "NeoTreeWinSeparator", "StatusLine", "StatusLineNC",
  }
  for _, g in ipairs(groups) do
    vim.api.nvim_set_hl(0, g, { bg = "none" })
  end
end

-- lua/plugins/ui.lua
return {

  --  ── Theme ──────────────────────────────────────────────────────────
  --
{
  "bitterhalt/neohellwal.nvim",
  name = "neohellwal",
  lazy = false,
  priority = 1000,
  config = function()
    require("neohellwal").setup({
      transparent_background = false,
      dim_inactive = false,
      no_italic = true,

      custom_colors = function(C)
        local U = require("neohellwal.utils.color")
        local muted = U.blend(C.foreground, C.background, 0.7) -- raise for brighter
        return {
          all = {
            comment = muted, -- also line numbers + sign column
            inlay_hints = muted,
            unnecessary = muted,
            specialcomment = muted,
          },
        }
      end,

      custom_highlights = function(C)
        return {
          all = {
            CursorLineNr = { fg = C.foreground, style = { "bold" } },
            Visual = { bg = C.foreground, fg = C.background },
            IblIndent = { fg = C.color8 },
            IblScope = { fg = C.foreground },
          },
        }
      end,
    })
    vim.cmd.colorscheme("neohellwal")
  end,
},
  --[[

          {
            "bitterhalt/neohellwal.nvim",
            name = "neohellwal",
            lazy = false,
            priority = 1000,
            opts = {},
            config = function()
              vim.cmd([[colorscheme neohellwal) --brackets here
              enable_transparency()
            end,
          },
  {
    "olimorris/onedarkpro.nvim",
    priority = 1000, -- Ensure it loads first
    config = function()
      vim.cmd.colorscheme "onedark"
      enable_transparency()
    end,
    opts = {}
  },

  {
    "ellisonleao/gruvbox.nvim",
    priority = 1000 ,
    config = function()
      vim.cmd.colorscheme "gruvbox"
      enable_transparency()
    end,
    opts = {}
  },

  --  {
    --    "catppuccin/nvim",
    --    name = "catppuccin",
    --    priority = 1000,   -- load first
    --    config = function()
      --      require("catppuccin").setup({
        --        flavour = "mocha",
        --        background = { light = "latte", dark = "mocha" },
        --        transparent_background = true,   -- matches dwm gaps/transparency
        --        term_colors = true,
        --        integrations = {
          --          neo_tree = true,
          --          which_key = true,
          --          indent_blankline = { enabled = true },
          --          bufferline = true,
          --          mini = { enabled = true },
          --        },
          --      })
          --      vim.cmd.colorscheme("catppuccin")
          --    end,
          --  },

          {
            "loctvl842/monokai-pro.nvim",
            lazy = false,
            priority = 1000,
            config = function()
              require("monokai-pro").setup({
                transparent_background = true,
                terminal_colors = true,
                devicons = true,
                filter = "octagon", --"machine", -- classic | octagon | pro | machine | ristretto | spectrum
                inc_search = "background", -- underline | background
                background_clear = {
                  "toggleterm",
                  "telescope",
                  "renamer",
                  "notify",
                  "neo-tree",
                  "which_key"
                },
                plugins = {
                  bufferline = {
                    underline_selected = false,
                    underline_visible = false,
                    underline_fill = false,
                    bold = true,
                  },
                  indent_blankline = {
                    context_highlight = "default", -- default | pro
                    context_start_underline = false,
                  },
                },
              })
              vim.cmd.colorscheme("monokai-pro")
            end,
          },
  {
    "folke/tokyonight.nvim",
    lazy = false,
    priority = 1000,
    config = function()
      vim.cmd.colorscheme "tokyonight-storm"
      enable_transparency()
    end,
    opts = {},
  },

          ]]
          --   -- ── Statusline ─────────────────────────────────────────────────────
          {
            "nvim-lualine/lualine.nvim",
            dependencies = { "nvim-tree/nvim-web-devicons" },
            config = function()
              require("lualine").setup({
                options = {
                  --theme = "tokyonight",
                  --theme = "monokai-pro"
                  theme = "neohellwal"
                  --theme = "gruvbox"
                },
                sections = {
                  lualine_a = { "mode" },
                  lualine_b = { "branch", "diff", "diagnostics" },
                  lualine_c = { { "filename", path = 1 } },   -- relative path
                  lualine_x = { "encoding", "fileformat", "filetype" },
                  lualine_y = { "progress" },
                  lualine_z = { "location" },
                },
              })
            end,
          },

          -- ── Buffer tabs ────────────────────────────────────────────────────
          {
            "akinsho/bufferline.nvim",
            version = "*",
            dependencies = "nvim-tree/nvim-web-devicons",
            config = function()
              require("bufferline").setup({
                options = {
                  mode = "buffers",
                  separator_style = "slant",
                  show_buffer_close_icons = true,
                  show_close_icon = false,
                  color_icons = true,
                  diagnostics = false,
                  offsets = {
                    {
                      filetype = "neo-tree",
                      text = "  File Explorer",
                      highlight = "Directory",
                      separator = true,
                    },
                  },
                },
              })
            end,
          },

          -- ── Indent guides ──────────────────────────────────────────────────
          {
            "lukas-reineke/indent-blankline.nvim",
            main = "ibl",
            config = function()
              require("ibl").setup({
                indent = { char = "│" },
                scope = { enabled = true },
              })
            end,
          },

          -- ── Dashboard (start screen) ───────────────────────────────────────
          {
            "nvimdev/dashboard-nvim",
            event = "VimEnter",
            dependencies = { "nvim-tree/nvim-web-devicons" },
            config = function()
              require("dashboard").setup({
                theme = "hyper",
                config = {
                  header = {
                    "",
                    "  ███╗   ██╗ ███████╗ ██████╗  ██╗   ██╗ ██╗ ███╗   ███╗",
                    "  ████╗  ██║ ██╔════╝██╔═══██╗ ██║   ██║ ██║ ████╗ ████║",
                    "  ██╔██╗ ██║ █████╗  ██║   ██║ ██║   ██║ ██║ ██╔████╔██║",
                    "  ██║╚██╗██║ ██╔══╝  ██║   ██║ ╚██╗ ██╔╝ ██║ ██║╚██╔╝██║",
                    "  ██║ ╚████║ ███████╗╚██████╔╝  ╚████╔╝  ██║ ██║ ╚═╝ ██║",
                    "  ╚═╝  ╚═══╝ ╚══════╝ ╚═════╝    ╚═══╝   ╚═╝ ╚═╝     ╚═╝",
                    "",
                  },
                  shortcut = {
                    { icon = "󰊳 ", desc = "Lazy update", action = "Lazy update", key = "u" },
                    { icon = " ", desc = "New file",    action = "enew",         key = "n" },
                    { icon = " ", desc = "Config",      action = "e ~/.config/nvim/init.lua", key = "c" },
                    { icon = " ", desc = "Quit",        action = "qa",           key = "q" },
                  },
                },
              })
            end,
          },

        }
