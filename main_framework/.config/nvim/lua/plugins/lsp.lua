return {
  "neovim/nvim-lspconfig",
  opts = {
    -- Inline type/parameter hints shift the text around the cursor.
    -- Toggle them for a session with <leader>uh; K shows a type on demand.
    inlay_hints = { enabled = false },
  },
}
