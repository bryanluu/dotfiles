-- Only for Main Framework. Loaded at the end of config/options.lua
if vim.env.SSH_TTY then
  vim.g.clipboard = "osc52"
end
