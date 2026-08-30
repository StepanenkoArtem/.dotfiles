return {
  "NvChad/nvim-colorizer.lua",
  event = { "BufReadPre", "BufNewFile" },
  -- config = true,
  opts = {
    -- CSS colour *names* (`green`, `red`, `tan`, `plum`, …) match inside ordinary
    -- identifiers — `green_banana`, `salmon_test.rb`, `linen` — and in virtualtext
    -- mode each match paints a `■` at end of line. Useless noise in a Rails repo,
    -- so names are off everywhere except the filetypes where they mean a colour.
    filetypes = {
      "*",
      css = { names = true },
      scss = { names = true },
      less = { names = true },
      sass = { names = true },
      html = { names = true },
    },
    user_default_options = {
      mode = "virtualtext",
      names = false,
    },
  },
}
