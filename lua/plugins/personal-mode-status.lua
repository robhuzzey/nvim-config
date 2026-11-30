return {
  {
    "nvim-lualine/lualine.nvim",
    opts = function(_, opts)
      local colors = require("config.mode_appearance").colors

      local function theme(color)
        return {
          a = {
            fg = "#1a1b26",
            bg = color.fg,
            gui = "bold",
          },
          b = {
            fg = color.fg,
            bg = color.bg,
          },
          c = {
            fg = "#c0caf5",
            bg = color.bg,
          },
        }
      end

      opts.options = opts.options or {}

      opts.options.theme = {
        normal = theme(colors.normal),
        insert = theme(colors.insert),
        visual = theme(colors.visual),
        replace = theme(colors.replace),
        command = theme(colors.command),
        terminal = theme(colors.other),
        inactive = {
          a = { fg = "#737994", bg = "#1a1b26" },
          b = { fg = "#737994", bg = "#1a1b26" },
          c = { fg = "#737994", bg = "#1a1b26" },
        },
      }

      opts.options.globalstatus = true

      opts.sections = opts.sections or {}
      opts.sections.lualine_a = {
        {
          "mode",
          padding = { left = 2, right = 2 },
        },
      }

      return opts
    end,
  },
}
