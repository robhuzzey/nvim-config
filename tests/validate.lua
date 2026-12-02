-- Run from the config directory with NVIM_APPNAME unset:
-- nvim --headless -u NONE -i NONE -n -l tests/validate.lua
-- Controls a separate Neovim instance; edits only unnamed buffers/temp fixtures.
assert(not vim.env.NVIM_APPNAME, "Unset NVIM_APPNAME to test the default configuration")
local results = {}
local child = vim.fn.jobstart({ vim.v.progpath, "--embed", "--headless", "-i", "NONE", "-n" }, { rpc = true })
assert(child > 0, "Could not start validation instance")
local function lua(code, args)
  return vim.rpcrequest(child, "nvim_exec_lua", code, args or {})
end
local function check(value, description)
  assert(value, description)
  results[#results + 1] = "PASS " .. description
  print(results[#results])
end
local function input(keys)
  vim.rpcrequest(child, "nvim_input", keys)
  vim.wait(80)
end
local function buffer(lines, ft, row, col)
  input("<Esc>")
  lua(
    [[
    local lines, ft, row, col = ...
    vim.cmd.enew({ bang = true })
    vim.bo.swapfile = false
    vim.bo.undofile = false
    vim.api.nvim_buf_set_lines(0, 0, -1, false, lines)
    vim.bo.filetype = ft
    vim.api.nvim_win_set_cursor(0, {row, col})
    local parser = vim.treesitter.get_parser(0)
    if parser then parser:parse() end
  ]],
    { lines, ft or "text", row or 1, col or 0 }
  )
end
local function line()
  return lua("return vim.api.nvim_get_current_line()")
end

local ok, err = xpcall(function()
  -- A headless instance has no UIEnter, which lazy.nvim normally uses for VeryLazy.
  lua([[
    vim.api.nvim_exec_autocmds('User', {pattern='VeryLazy'})
    vim.opt.clipboard = '' -- don't overwrite the user's OS clipboard in tests
    require('lazy').load({plugins={'mini.ai','mini.surround','mini.splitjoin','flash.nvim','blink.cmp','nvim-treesitter'}})
  ]])
  check(lua("return vim.fn.stdpath('config')") == vim.fn.stdpath("config"), "default config path without NVIM_APPNAME")
  check(lua("return vim.g.colors_name ~= nil and vim.v.errmsg == ''"), "startup without Lua errors")
  check(
    lua([[
    local cfg = require('lazy.core.config')
    local lock = vim.json.decode(table.concat(vim.fn.readfile(vim.fn.stdpath('config')..'/lazy-lock.json'), '\n'))
    for name, entry in pairs(lock) do
      local plugin = assert(cfg.plugins[name], name)
      local sha = vim.trim(vim.fn.system({'git', '-C', plugin.dir, 'rev-parse', 'HEAD'}))
      assert(sha == entry.commit, name .. ' differs from lock')
    end
    return not cfg.plugins['CopilotChat.nvim'] and not cfg.plugins['jsx-element.nvim'] and not cfg.plugins['mini.files']
  ]]),
    "all 34 locked revisions and no old-config plugins enabled"
  )
  check(lua("return require('flash.config').highlight.backdrop == false"), "Flash backdrop disabled")
  for _, key in ipairs({ "s", "S", "gsa", "gsr", "gsd", "gS", "  ", " e" }) do
    check(lua("return vim.fn.maparg(..., 'n') ~= ''", { key }), "mapping " .. key)
  end
  check(lua("return vim.fn.maparg('s', 'x') ~= '' and vim.fn.maparg('S', 'x') ~= ''"), "Visual Flash mappings")
  check(lua("return vim.fn.maparg('J', 'n') == ''"), "native J retained (no old structural override)")
  check(
    lua("return MiniAi.config.mappings.inside_next == 'in' and MiniAi.config.mappings.inside_last == 'il'"),
    "next/previous mini.ai text objects"
  )

  buffer({ "call(alpha, beta, gamma)" }, "typescript", 1, 7)
  input('via"zy')
  check(lua("return vim.fn.getreg('z')") == "alpha", "via selects argument")
  input('vina"zy')
  check(lua("return vim.fn.getreg('z')") == "beta", "vina selects next argument")
  input('vila"zy')
  check(lua("return vim.fn.getreg('z')") == "alpha", "vila selects previous argument")
  buffer({ "function greet() {", "  return 1;", "}" }, "typescript", 2, 3)
  input('vaf"zy')
  check(lua("return vim.fn.getreg('z'):find('function greet', 1, true) ~= nil"), "Tree-sitter function text object")
  buffer({ "const App = () => <button onClick={() => 1}>Hi</button>;" }, "typescriptreact")
  check(
    lua(
      "return vim.treesitter.get_parser(0):lang() == 'tsx' and not vim.treesitter.get_parser(0):parse()[1]:root():has_error()"
    ),
    "TSX parser accepts JSX arrow functions"
  )

  buffer({ "word" })
  input('gsaiw"')
  check(line() == '"word"', "gsa adds surroundings")
  input("gsr\"'")
  check(line() == "'word'", "gsr replaces surroundings")
  input("gsd'")
  check(line() == "word", "gsd removes surroundings")
  input('viwgsa"')
  check(line() == '"word"', "Visual gsa adds surroundings")
  buffer({ "const values = [1, 2];" }, "typescript", 1, 16)
  input("gS")
  check(lua("return vim.api.nvim_buf_line_count(0) > 1"), "gS splits an array")
  input("gS")
  check(lua("return vim.api.nvim_buf_line_count(0) == 1"), "gS joins an array")

  buffer({ "mode test" })
  local foreground = lua("return vim.api.nvim_get_hl(0, {name='Normal',link=false}).fg")
  local modes = {
    { "", "n", "1E1E2E" },
    { "i", "i", "192D24" },
    { "v", "v", "29233D" },
    { "V", "V", "29233D" },
    { "<C-v>", "\22", "29233D" },
    { "R", "R", "38232A" },
    { ":", "c", "332D20" },
  }
  for _, entry in ipairs(modes) do
    input("<Esc>")
    if entry[1] ~= "" then
      input(entry[1])
    end
    local state = lua("return {vim.api.nvim_get_mode().mode, vim.api.nvim_get_hl(0,{name='Normal',link=false})}")
    check(
      state[1] == entry[2] and state[2].bg == tonumber(entry[3], 16) and state[2].fg == foreground,
      "mode " .. entry[2] .. " background and preserved foreground"
    )
  end
  input("<Esc>")
  check(
    lua([[
    local function expected()
      local function hl(name) return vim.api.nvim_get_hl(0,{name=name,link=false}) end
      return hl('Visual').bg == 0x475B80 and hl('Visual').fg == 0xFFFFFF
        and hl('FlashLabel').bg == 0x67E8F9 and hl('FlashLabel').fg == 0 and hl('FlashLabel').bold
        and hl('LineNr').fg == 0x8B91A7 and hl('LspInlayHint').fg == 0xA0A8BC
        and hl('Normal').bg == 0x1E1E2E
    end
    assert(expected())
    vim.cmd.colorscheme(vim.g.colors_name)
    assert(expected())
    dofile(vim.fn.stdpath('config')..'/lua/config/autocmds.lua')
    dofile(vim.fn.stdpath('config')..'/lua/config/autocmds.lua')
    return expected() and #vim.api.nvim_get_autocmds({group='PersonalReadability'}) == 3
  ]]),
    "readability highlights survive colourscheme changes and reload without duplicate autocommands"
  )

  buffer({ "migrationAlpha migrationBeta", "" }, "text", 2, 0)
  input("imigration")
  lua("require('blink.cmp').show({providers={'buffer'}})")
  check(
    vim.wait(5000, function()
      return lua("return require('blink.cmp').is_visible()")
    end, 50),
    "completion menu opens"
  )
  input("<C-n>")
  local selected = lua("return require('blink.cmp').get_selected_item().label")
  input("<C-p>")
  local previous = lua("return require('blink.cmp').get_selected_item().label")
  check(selected ~= previous, "Ctrl+n / Ctrl+p navigate completion")
  input("<Tab>")
  check(line() == previous and not lua("return require('blink.cmp').is_visible()"), "Tab accepts completion")
  buffer({ "" }, "text")
  input("i<Tab><Esc>")
  check(line():match("^%s+$") ~= nil, "Tab falls back to indentation")

  buffer({ "editor" })
  local editor = lua("return vim.api.nvim_get_current_win()")
  lua([[
    _G.validation_terminal = Snacks.terminal.open(nil, {
      shell=vim.fn.has('win32')==1 and 'cmd.exe' or '/bin/sh',
      count=99, auto_close=false,
    })
  ]])
  vim.wait(100)
  check(
    lua(
      "return validation_terminal.opts.position == 'bottom' and vim.api.nvim_win_get_height(validation_terminal.win) < vim.o.lines * 0.6"
    ),
    "shell terminal opens as bottom split"
  )
  check(lua("return vim.fn.maparg('<C-k>','t',false,true).desc == 'Go to Upper Window'"), "terminal Ctrl+k mapping")
  input("<C-k>")
  check(lua("return vim.api.nvim_get_current_win()") == editor, "Ctrl+k returns from terminal to editor")
  lua("validation_terminal:hide()")
  check(
    lua("return vim.fn.jobwait({vim.b[validation_terminal.buf].terminal_job_id},0)[1] == -1"),
    "hidden shell remains running"
  )
  lua("vim.fn.jobstop(vim.b[validation_terminal.buf].terminal_job_id); validation_terminal:close()")

  lua("_G.validation_explorer = Snacks.explorer({cwd=vim.fn.stdpath('config')})")
  check(
    vim.wait(3000, function()
      return lua("return validation_explorer and not validation_explorer.closed")
    end, 50),
    "Snacks Explorer opens"
  )
  lua("validation_explorer:close()")
  print("ALL MIGRATION CHECKS PASSED")
end, debug.traceback)
vim.fn.jobstop(child)
if not ok then
  print(err)
  vim.cmd.cquit()
end
