-- Generic database environment indicator for vim-dadbod-ui sessions.
--
-- Inert unless NVIM_DB_ENV is set (for example by an external launcher script).
--   NVIM_DB_ENV      environment key: dev | qa | prod (anything else gets a neutral style)
--   NVIM_DB_CLUSTER  optional free-text label, shown after the environment
-- No connection details live here; the launcher owns connectivity and credentials.
local M = {}

-- Environment colours reuse the mode-background palette from autocmds.lua:
-- DEV green, QA orange, PROD red. Static, so they ignore Vim mode changes.
local palette = {
  dev = { title = "DEV", bg = "#192D24", fg = "#A6E3A1" },
  qa = { title = "QA", bg = "#332D20", fg = "#FAB387" },
  prod = { title = "PRODUCTION", bg = "#38232A", fg = "#F38BA8" },
}
local neutral = { bg = "#29233D", fg = "#CDD6F4" }

local env = vim.env.NVIM_DB_ENV
local hl_name = "DatabaseEnvironment"
local winbar_expr = "%{%v:lua.require'config.database'.winbar()%}"

function M.enabled()
  return env ~= nil and env ~= ""
end

local function style()
  return palette[(env or ""):lower()] or vim.tbl_extend("force", neutral, { title = (env or ""):upper() })
end

--- Text such as "󰆼 PRODUCTION · Green".
function M.label()
  local cluster = vim.env.NVIM_DB_CLUSTER
  local text = "󰆼 " .. style().title
  if cluster and cluster ~= "" then
    text = text .. " · " .. cluster
  end
  return text
end

--- Lualine `color` table: bold, fixed colours, independent of the current mode.
function M.lualine_color()
  local s = style()
  return { fg = s.fg, bg = s.bg, gui = "bold" }
end

local function is_database_buffer(buf)
  local ft = vim.bo[buf].filetype
  return ft == "dbui" or ft == "dbout" or vim.b[buf].dbui_db_key_name ~= nil
end

--- Evaluated by the window-local winbar for each window being drawn.
function M.winbar()
  local win = vim.g.statusline_winid
  local buf = win and vim.api.nvim_win_is_valid(win) and vim.api.nvim_win_get_buf(win) or 0
  if not is_database_buffer(buf) then
    return ""
  end
  return "%#" .. hl_name .. "# " .. M.label() .. " %*"
end

-- Show the winbar only in database windows; give it back when the window shows something else.
local function refresh_window(win)
  if not vim.api.nvim_win_is_valid(win) or vim.api.nvim_win_get_config(win).relative ~= "" then
    return
  end
  local wanted = is_database_buffer(vim.api.nvim_win_get_buf(win))
  local current = vim.wo[win].winbar
  if wanted and current == "" then
    vim.wo[win].winbar = winbar_expr
  elseif not wanted and current == winbar_expr then
    vim.wo[win].winbar = ""
  end
end

local function apply_highlight()
  local s = style()
  vim.api.nvim_set_hl(0, hl_name, { fg = s.fg, bg = s.bg, bold = true })
end

function M.setup()
  if not M.enabled() then
    return
  end
  local group = vim.api.nvim_create_augroup("DatabaseEnvironment", { clear = true })
  apply_highlight()
  vim.api.nvim_create_autocmd("ColorScheme", {
    group = group,
    desc = "Keep the database environment highlight after colourscheme changes",
    callback = apply_highlight,
  })
  vim.api.nvim_create_autocmd({ "BufWinEnter", "FileType", "WinEnter" }, {
    group = group,
    desc = "Show the database environment in database windows",
    callback = function()
      refresh_window(vim.api.nvim_get_current_win())
    end,
  })
  -- Windows that already exist (autocmds.lua loads after startup commands such as `-c DBUI`).
  for _, win in ipairs(vim.api.nvim_list_wins()) do
    refresh_window(win)
  end
end

return M
