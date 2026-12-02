-- Persistent database environment indicator in the statusline.
-- Adds nothing unless NVIM_DB_ENV is set, so plain `nvim` is unchanged.
-- Window indicators and highlights live in lua/config/database.lua.
return {
  {
    "nvim-lualine/lualine.nvim",
    optional = true,
    opts = function(_, opts)
      local database = require("config.database")
      if not database.enabled() then
        return
      end
      -- First item after the mode: fixed colours, so it stays put in every Vim mode.
      table.insert(opts.sections.lualine_b, 1, {
        database.label,
        color = database.lualine_color,
        separator = "",
        padding = { left = 1, right = 1 },
      })
    end,
  },
}
