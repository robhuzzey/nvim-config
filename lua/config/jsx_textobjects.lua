local M = {}

function M.select(inner)
  local ok, node = pcall(vim.treesitter.get_node)

  if not ok then
    node = nil
  end

  while node and node:type() ~= "jsx_element" do
    node = node:parent()
  end

  -- Fall back to native Vim tag selection.
  if not node then
    vim.cmd("normal! v" .. (inner and "it" or "at"))
    return
  end

  local sr, sc, er, ec = node:range()

  if inner then
    local opening = node:field("open_tag")[1]
    local closing = node:field("close_tag")[1]

    if not opening or not closing then
      return
    end

    local _, _, open_row, open_col = opening:range()
    local close_row, close_col = closing:range()

    sr, sc = open_row, open_col
    er, ec = close_row, close_col
  end

  if sr == er and sc == ec then
    return
  end

  vim.api.nvim_win_set_cursor(0, { sr + 1, sc })
  vim.cmd("normal! v")

  if ec == 0 then
    er = er - 1
    ec = #vim.api.nvim_buf_get_lines(0, er, er + 1, false)[1]
  end

  vim.api.nvim_win_set_cursor(0, {
    er + 1,
    math.max(0, ec - 1),
  })
end

function M.setup()
  vim.api.nvim_create_autocmd("FileType", {
    group = vim.api.nvim_create_augroup("PersonalJSXTextObjects", { clear = true }),
    pattern = {
      "javascript",
      "javascriptreact",
      "typescriptreact",
    },
    callback = function(event)
      vim.keymap.set({ "x", "o" }, "it", function()
        M.select(true)
      end, {
        buffer = event.buf,
        desc = "Inside JSX tag",
      })

      vim.keymap.set({ "x", "o" }, "at", function()
        M.select(false)
      end, {
        buffer = event.buf,
        desc = "Around JSX tag",
      })
    end,
  })
end

return M
