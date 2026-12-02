-- Database environment indicator checks. Run from the config directory, NVIM_APPNAME unset:
--   nvim --headless -u NONE -i NONE -n -l tests/validate-database.lua
-- Starts separate Neovim instances with NVIM_DB_ENV set (or not); touches no database.
assert(not vim.env.NVIM_APPNAME, "Unset NVIM_APPNAME to test the default configuration")

local function start(env)
  local opts = { rpc = true }
  if env then
    opts.env = env
  end
  local child = vim.fn.jobstart({ vim.v.progpath, "--embed", "--headless", "-i", "NONE", "-n" }, opts)
  assert(child > 0, "could not start instance")
  return child
end

local function lua(child, code, args)
  return vim.rpcrequest(child, "nvim_exec_lua", code, args or {})
end

local function check(value, description)
  assert(value, description)
  print("PASS " .. description)
end

local function ready(child)
  -- A headless instance has no UIEnter, which lazy.nvim uses for VeryLazy.
  lua(
    child,
    "vim.api.nvim_exec_autocmds('User', {pattern='VeryLazy'}); require('lazy').load({plugins={'lualine.nvim'}})"
  )
  vim.wait(300)
end

local expectations = {
  dev = { title = "DEV", bg = 0x192D24, fg = 0xA6E3A1 },
  qa = { title = "QA", bg = 0x332D20, fg = 0xFAB387 },
  prod = { title = "PRODUCTION", bg = 0x38232A, fg = 0xF38BA8 },
}

local ok, err = xpcall(function()
  -- Without NVIM_DB_ENV nothing changes.
  local plain = start(nil)
  ready(plain)
  check(not lua(plain, "return require('config.database').enabled()"), "inert without NVIM_DB_ENV")
  check(lua(plain, "return vim.o.winbar == ''"), "no global winbar without NVIM_DB_ENV")
  check(
    lua(
      plain,
      [[
      for _, c in ipairs(require('lualine').get_config().sections.lualine_b) do
        if type(c) == 'table' and c[1] == require('config.database').label then return false end
      end
      return true
    ]]
    ),
    "no statusline component without NVIM_DB_ENV"
  )
  vim.fn.jobstop(plain)

  for name, want in pairs(expectations) do
    local child = start({ NVIM_DB_ENV = name, NVIM_DB_CLUSTER = "Green" })
    ready(child)
    check(lua(child, "return require('config.database').enabled()"), name .. ": enabled")

    local hl = lua(child, "return vim.api.nvim_get_hl(0, {name='DatabaseEnvironment', link=false})")
    check(hl.bg == want.bg and hl.fg == want.fg and hl.bold, name .. ": highlight colours")

    local label = lua(child, "return require('config.database').label()")
    check(label:find(want.title, 1, true) and label:find("Green", 1, true), name .. ": label '" .. label .. "'")

    -- Statusline: rendered text includes the environment in every mode; the Normal mode background still changes.
    local seen = {}
    for _, keys in ipairs({ "", "i", "v", ":" }) do
      vim.rpcrequest(child, "nvim_input", "<Esc>")
      vim.wait(50)
      if keys ~= "" then
        vim.rpcrequest(child, "nvim_input", keys)
        vim.wait(100)
      end
      local rendered = lua(
        child,
        [[
        local s = vim.api.nvim_eval_statusline(vim.o.statusline, { highlights = true })
        return { text = s.str, bg = vim.api.nvim_get_hl(0, {name='Normal', link=false}).bg }
      ]]
      )
      check(
        rendered.text:find(want.title, 1, true),
        name .. ": statusline shows environment in mode '" .. (keys == "" and "n" or keys) .. "'"
      )
      seen[rendered.bg] = true
    end
    vim.rpcrequest(child, "nvim_input", "<Esc>")
    check(vim.tbl_count(seen) > 1, name .. ": mode-dependent Normal backgrounds still change")

    local color = lua(child, "return require('config.database').lualine_color()")
    check(
      color.bg == string.format("#%06X", want.bg) and color.fg == string.format("#%06X", want.fg),
      name .. ": component colour is fixed"
    )

    -- Window indicators: database buffers get a winbar, ordinary buffers do not.
    local result = lua(
      child,
      [[
      local out = {}
      vim.cmd.enew()
      vim.bo.filetype = 'dbout'
      vim.api.nvim_exec_autocmds('BufWinEnter', {})
      out.dbout = vim.wo.winbar
      out.dbout_text = vim.api.nvim_eval_statusline(vim.wo.winbar, { use_winbar = true, winid = vim.api.nvim_get_current_win() }).str
      vim.cmd.enew()
      vim.bo.filetype = 'lua'
      vim.api.nvim_exec_autocmds('BufWinEnter', {})
      out.plain = vim.wo.winbar
      return out
    ]]
    )
    check(
      result.dbout ~= "" and result.dbout_text:find(want.title, 1, true),
      name .. ": database window winbar shows environment"
    )
    check(result.plain == "", name .. ": ordinary window has no winbar")
    vim.fn.jobstop(child)
  end
  print("ALL DATABASE ENVIRONMENT CHECKS PASSED")
end, debug.traceback)

if not ok then
  print(err)
  vim.cmd.cquit()
end
