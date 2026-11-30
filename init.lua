-- bootstrap lazy.nvim, LazyVim and your plugins
require("config.lazy")

-- Personal configuration bootstrap
require("config.protected_keymaps").setup()
require("config.mode_appearance").setup()
