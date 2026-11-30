local M = {}

M.colors = {
  normal  = { fg = "#7aa2f7", bg = "#252e45" },
  insert  = { fg = "#9ece6a", bg = "#28382a" },
  visual  = { fg = "#bb9af7", bg = "#382d49" },
  replace = { fg = "#f7768e", bg = "#422a35" },
  command = { fg = "#e0af68", bg = "#40372a" },
  other   = { fg = "#7dcfff", bg = "#263840" },
}

function M.current()
  local mode = vim.api.nvim_get_mode().mode
  local first = mode:sub(1, 1)

  if first == "i" then
    return "insert"
  elseif first == "v" or first == "V"
      or first == "\22" or first == "s"
      or first == "S" or first == "\19" then
    return "visual"
  elseif first == "R" then
    return "replace"
  elseif first == "c" then
    return "command"
  elseif first == "n" then
    return "normal"
  end

  return "other"
end

function M.apply()
  local color = M.colors[M.current()]

  vim.api.nvim_set_hl(0, "PersonalCursor", {
    fg = "#1a1b26",
    bg = color.fg,
  })

  vim.api.nvim_set_hl(0, "CursorLine", {
    bg = color.bg,
  })

  vim.api.nvim_set_hl(0, "CursorLineNr", {
    fg = color.fg,
    bg = color.bg,
    bold = true,
  })
end

function M.setup()
  vim.opt.guicursor = table.concat({
    "n-v-c:block-PersonalCursor",
    "i-ci-ve:ver25-PersonalCursor",
    "r-cr:hor20-PersonalCursor",
    "o:hor50-PersonalCursor",
  }, ",")

  vim.opt.cursorline = true
  vim.opt.termguicolors = true

  local group = vim.api.nvim_create_augroup(
    "PersonalModeAppearance",
    { clear = true }
  )

  vim.api.nvim_create_autocmd({
    "ModeChanged",
    "ColorScheme",
    "VimEnter",
  }, {
    group = group,
    callback = M.apply,
  })

  M.apply()
end

return M
