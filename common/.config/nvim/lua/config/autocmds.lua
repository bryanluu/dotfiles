-- Autocmds are automatically loaded on the VeryLazy event
-- Default autocmds that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/autocmds.lua
--
-- Add any additional autocmds here
-- with `vim.api.nvim_create_autocmd`
--
-- Or remove existing autocmds by their group name (which is prefixed with `lazyvim_` for the defaults)
-- e.g. vim.api.nvim_del_augroup_by_name("lazyvim_wrap_spell")
-- lua/config/autocmds.lua
vim.api.nvim_create_autocmd("FileType", {
  pattern = { "markdown", "gitcommit", "text" },
  callback = function()
    vim.opt_local.textwidth = 80
    vim.opt_local.wrap = true
    vim.opt_local.linebreak = true
    vim.opt_local.formatoptions:append("t")
  end,
  desc = "Hard wrap prose filetypes at 80 cols",
})

-- The list is shared with draft-commit. Each line is ":code: what it means", with a * before the meaning of everyday ones
local function read_gitmojis()
  local items = {}
  local file = io.open(vim.fn.expand("~/.dotfiles/common/shared/gitmoji.txt"))
  if not file then
    return items
  end
  for line in file:lines() do
    local code, desc = line:match("^(:[%w_+-]+:)%s+%*?%s*(.+)")
    if code then
      table.insert(items, { code = code, desc = desc })
    end
  end
  file:close()
  return items
end

local function pick_gitmoji()
  vim.ui.select(read_gitmojis(), {
    prompt = "Gitmoji",
    format_item = function(item)
      return string.format("%-24s %s", item.code, item.desc)
    end,
  }, function(choice)
    if choice then
      vim.cmd("stopinsert")
      vim.api.nvim_put({ choice.code }, "c", true, true)
      vim.cmd("startinsert!")
    end
  end)
end

vim.api.nvim_create_autocmd("FileType", {
  pattern = "gitcommit",
  callback = function(args)
    vim.keymap.set({ "n", "i" }, "<C-g>e", pick_gitmoji, { buffer = args.buf, desc = "Insert gitmoji code" })
  end,
})
