-- Open the entry under the cursor and close the listing, i.e., first show the original
-- file again. The dir plugin uses `:keepalt`, so that's the alternate file. Without one
-- (e.g., after `nvim some/dir`), the listing stays open.
for lhs, cmd in pairs({
  ["<C-d>"] = "vertical diffsplit",
  ["<C-t>"] = "tab split",
  ["<C-v>"] = "vertical split",
  ["<C-x>"] = "split",
}) do
  vim.keymap.set("n", lhs, function()
    local entry = vim.api.nvim_get_current_line()
    local path = vim.fs.joinpath(vim.api.nvim_buf_get_name(0), entry)
    vim.cmd("silent! buffer #")
    vim.cmd(cmd .. " " .. vim.fn.fnameescape(path))
  end, { buffer = true, desc = "Close listing and open entry: " .. cmd })
end

vim.opt_local.statuscolumn = "%{%v:lua.require'core.statusline'.directory()%}"
vim.opt_local.foldcolumn = "0"
