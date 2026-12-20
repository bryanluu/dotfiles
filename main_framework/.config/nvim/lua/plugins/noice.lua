return {
  "folke/noice.nvim",
  opts = {
    lsp = {
      signature = {
        -- Don't pop up signature help on every "(". Heavily overloaded
        -- TypeScript functions (e.g. Hono's app.get) cover the whole window.
        -- Open it on demand instead: <C-k> in insert mode, gK in normal mode.
        auto_open = { enabled = false },
        opts = { size = { max_height = 8, max_width = 80 } },
      },
    },
  },
}
