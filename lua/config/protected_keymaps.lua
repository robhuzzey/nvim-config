local M = {}

-- Add your protected personal mappings here.

M.keys = {
  { mode = { "n", "x" }, lhs = "J", rhs = "}", desc = "Jump paragraph down" },
  { mode = { "n", "x" }, lhs = "K", rhs = "{", desc = "Jump paragraph up" },
}

function M.apply(buf)
  for _, key in ipairs(M.keys) do
    local opts = {
      desc = key.desc,
      silent = true,
      noremap = true,
    }

    if buf then
      opts.buffer = buf
    end

    vim.keymap.set(key.mode, key.lhs, key.rhs, opts)
  end
end

function M.setup()
  M.apply()

  local group = vim.api.nvim_create_augroup("PersonalProtectedKeymaps", { clear = true })

  vim.api.nvim_create_autocmd({
    "LspAttach",
    "FileType",
    "BufEnter",
  }, {
    group = group,
    callback = function(event)
      vim.schedule(function()
        if not vim.api.nvim_buf_is_valid(event.buf) then
          return
        end

        if vim.bo[event.buf].buftype == "" then
          M.apply(event.buf)
        end
      end)
    end,
  })
end

return M
