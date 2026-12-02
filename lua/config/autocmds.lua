local group = vim.api.nvim_create_augroup("PersonalReadability", { clear = true })

-- Override only the requested attributes, including after a colourscheme change.
local function highlight(name, attrs)
  local current = vim.api.nvim_get_hl(0, { name = name, link = false })
  vim.api.nvim_set_hl(0, name, vim.tbl_extend("force", current, attrs))
end

local function apply_custom_highlights()
  highlight("Visual", {
    bg = "#475B80",
    fg = "#FFFFFF",
  })

  highlight("FlashLabel", {
    bg = "#67E8F9",
    fg = "#000000",
    bold = true,
  })

  highlight("LineNr", {
    fg = "#8B91A7",
  })

  highlight("LspInlayHint", {
    fg = "#A0A8BC",
  })
end

vim.api.nvim_create_autocmd("ColorScheme", {
  group = group,
  desc = "Apply custom readability highlights",
  callback = apply_custom_highlights,
})

apply_custom_highlights()

local mode_backgrounds = {
  n = "#1E1E2E", -- Normal
  i = "#192D24", -- Insert
  v = "#29233D", -- Visual
  V = "#29233D", -- Visual Line
  ["\22"] = "#29233D", -- Visual Block
  R = "#38232A", -- Replace
  c = "#332D20", -- Command
}

local function update_mode_background()
  local mode = vim.api.nvim_get_mode().mode
  local bg = mode_backgrounds[mode] or mode_backgrounds[mode:sub(1, 1)] or mode_backgrounds.n

  local hl = vim.api.nvim_get_hl(0, {
    name = "Normal",
    link = false,
  })

  hl.bg = bg

  vim.api.nvim_set_hl(0, "Normal", hl)
end

vim.api.nvim_create_autocmd({
  "ModeChanged",
  "ColorScheme",
}, {
  group = group,
  desc = "Update background based on Vim mode",
  callback = update_mode_background,
})

update_mode_background()

-- Database environment indicator (inert unless NVIM_DB_ENV is set by a launcher).
require("config.database").setup()
