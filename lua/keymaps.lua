local imap = require("utils").imap
local nmap = require("utils").nmap
local vmap = require("utils").vmap
local utils = require("utils")

-- Override default behaviour
nmap("<C-e>", "3<C-e>", "Scroll down more")
nmap("<C-y>", "3<C-y>", "Scroll up more")
nmap("1<C-g>", "1<C-g>", "Print full path of current file name") -- Otherwise tmux-sessionizer is started
imap("<C-l>", "<C-X><C-l>", "Complete lines")
imap("<C-]>", "<C-X><C-f>", "Complete file names")

vim.keymap.set('t', '<C-[>', '<Esc>')

vim.keymap.set('n', '-', '<Plug>(nvim-dir-up)')

nmap("_", function()
  if vim.v.count == 0 then
    local cur_height = vim.api.nvim_win_get_height(0)
    local total_height = vim.o.lines - 2
    if (total_height > cur_height) and (cur_height > total_height / 2) then
      vim.cmd("resize " .. math.floor(total_height / 2)) -- equalize
    else
      vim.cmd("wincmd _") -- maximize
    end
  else
    vim.cmd(vim.v.count .. "wincmd _") -- set to count
  end
end, "Maximize/equalize win height or set to [count]")

nmap("|", function()
  if vim.v.count == 0 then
    local cur_width = vim.api.nvim_win_get_width(0)
    local total_width = vim.o.columns
    if (total_width >= cur_width) and (cur_width > total_width / 2) then
      vim.cmd("vertical resize " .. math.floor(total_width / 2)) -- equalize
    else
      local windows = vim.api.nvim_tabpage_list_wins(vim.api.nvim_get_current_tabpage())
      for _, winid in ipairs(windows) do
        vim.fn.win_execute(winid, "set nowrap")
      end
      vim.cmd(total_width - 10 .. "wincmd |") -- maximize
    end
  else
    vim.cmd(vim.v.count .. "wincmd |")
  end
end, "Maximize/equalize win width or set to [count]")

-- Navigation
local tmux_navigate = function(keymap)
  local cfg = vim.api.nvim_win_get_config(0)
  local directions = {
    ["<A-h>"] = { "Left", "-L" },
    ["<A-l>"] = { "Right", "-R" },
    ["<A-j>"] = { "Down", "-D" },
    ["<A-k>"] = { "Up", "-U" },
  }
  -- Navigate with Tmux when in a floating window
  if cfg.external or #cfg.relative ~= 0 then
    vim.system({ "tmux", "select-pane", directions[keymap][2] })
  else
    vim.cmd(string.format("TmuxNavigate%s", directions[keymap][1]))
  end
end

vim.cmd([[let g:tmux_navigator_no_mappings = 1]])
vim.keymap.set({ "n", "t", "i" }, "<A-h>", function()
  tmux_navigate("<A-h>")
end, { silent = true, desc = "Navigate left" })
vim.keymap.set({ "n", "t", "i" }, "<A-j>", function()
  tmux_navigate("<A-j>")
end, { silent = true, desc = "Navigate down" })
vim.keymap.set({ "n", "t", "i" }, "<A-k>", function()
  tmux_navigate("<A-k>")
end, { silent = true, desc = "Navigate up" })
vim.keymap.set({ "n", "t", "i" }, "<A-l>", function()
  tmux_navigate("<A-l>")
end, { silent = true, desc = "Navigate right" })

nmap("g<c-f>", "<cmd>vsplit | execute 'normal gf'<cr>", "Edit file under cursor in new vsplit.")
nmap("g<c-s-f>", "<cmd>split | execute 'normal gf'<cr>", "Edit file under cursor in new vsplit.")
nmap("g<c-t>", "<cmd>tab split | execute 'normal <c-]>'<cr>", "Jump to definition in new tab.")
nmap("g<c-v>", "<cmd>vsplit | execute 'normal <c-]>'<cr>", "Jump to definition in new vertical split.")
nmap("g<c-x>", "<cmd>split | execute 'normal <c-]>'<cr>", "Jump to definition in new horizontal split.")
nmap("<leader>tq", function()
  local tabpages = vim.api.nvim_list_tabpages()
  if #tabpages == 1 then
    vim.cmd.tabnew()
    vim.cmd.tabprevious()
  end
  vim.cmd.tabclose()
end, "Close the current tab")
nmap("<leader>tQ", function()
  local tabpages = vim.api.nvim_list_tabpages()
  if #tabpages == 1 then
    vim.cmd.tabnew()
    vim.cmd.tabprevious()
  end
  vim.cmd.tabclose({bang=true})
end, "Force close the current tab")
nmap("<C-Tab>", function()
  if vim.fn.tabpagenr("#") ~= 0 then
    vim.cmd("normal! g\t")
  else
    vim.cmd.tabnext()
  end
end, "Go to last accessed tab or next tab")
nmap("g<c-o>", function()
  local previous_file = vim.fn.expand("%:p")
  local jump_count = 0
  while jump_count < 100 do
    vim.cmd.normal({ args = { "" }, bang = true })
    jump_count = jump_count + 1
    local current_file = vim.fn.expand("%:p")
    if current_file ~= previous_file and current_file ~= "" then
      vim.api.nvim_command("bwipe #")
      return
    end
  end
end, "Go back to previously visited file and bufwipe current file")

-- Terminal mode mappings
vim.keymap.set('t', '<c-tab>', function()
  if #vim.api.nvim_list_tabpages() > 1 then
    return '<c-\\><c-n>g<tab>'
  end
end, {desc = "Switch to last accessed tab", expr = true})

-- Insert tags
nmap("<leader>ki", [[o<item></item>O]], "Set markdown options tw=80")
nmap("<leader>kq", [[o<quote></quote>O]], "Set markdown options tw=80")

-- Miscellaneous mappings
vim.keymap.set("x" , "<leader>b", "2sa*", { desc = "Put ** around visual selection", remap = true })
vim.keymap.set("x" , "<leader>i", "sa*", { desc = "Put * around visual selection", remap = true })
vim.keymap.set("x" , "<leader>u", "sa_", { desc = "Put _ around visual selection", remap = true })
vim.keymap.set(
  { "n", "t", "i", "x" },
  "<c-q>",
  [[<c-\><c-n>]],
  { desc = "Go to normal mode" }
)
vim.keymap.set({ "x" }, "q", "sa`", { desc = "Put backticks around visual selection", remap = true })
nmap("co", "m`0:%s///gn<cr>", "[c]ount [o]ccurrences")
nmap("cp", "m`:g//number<cr>", "o[c]currences [p]review")
nmap("gcp", "m`:.,$g//number<cr>", "o[c]currences [p]review from here till end")
nmap("<C-W>^", "<cmd>vsp #<cr>", "Edit alternate file in vertical split")
nmap("<C-W>N", "<cmd>vnew<cr>", "Create [N]ew vertical window")
nmap("<C-W>D", function()
  for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    if vim.api.nvim_win_get_config(win).relative == "" then
      vim.api.nvim_win_call(win, function()
        local file_name = vim.fn.fnamemodify(vim.api.nvim_buf_get_name(vim.api.nvim_win_get_buf(win)), ":.")
        if vim.wo.diff then
          vim.notify(string.format("diffoff: %s", file_name))
          vim.cmd("diffoff")
        else
          vim.notify(string.format("diffthis: %s", file_name))
          vim.cmd("diffthis")
        end
      end)
    end
  end
end, "Toggle diff mode for normal windows in tabpage")
nmap("<leader>ly", "<cmd>Lazy<cr>", "Show plugins")
nmap("<leader>I", "<cmd>Inspect<cr>", "[i]nspect current position")
nmap("<leader>sa", [[:s/\%>.c]], "[s]ubstitute [a]fter")

nmap("g<C-j>", "mzJ`z", "Join lines without moving cursor")

---Split input string by separator.
---@param inputstr string
---@param sep string
---@return string[]
local split = function(inputstr, sep)
  local t = {}
  if sep == "" then
    return t
  end
  for str in string.gmatch(inputstr, "([^"..sep.."]+)") do
    table.insert(t, str)
  end
  return t
end

---Strip a prefexi from a path.
---@param string path
---@param prefix string
---@return string
local strip_prefix = function(path, prefix)
  local result = {}
  local split_prefix = split(prefix, "/")
  for i, p in ipairs(split(path, "/")) do
    if p ~= split_prefix[i] then
      table.insert(result, p)
    end
  end
  return table.concat(result, "/")
end

---Get relative path of the current file.
---Try stripping the LSP workspace prefix and 
---@return string
local get_relative_path = function()
  local path = vim.fn.expand("%")
  local workspaces = vim.lsp.buf.list_workspace_folders()
  if workspaces[1] then
    path = vim.fn.fnamemodify(vim.fn.expand("%:p"), ":s?" .. workspaces[1] .. "/??")
  end
  if vim.fn.isabsolutepath(path) then
    path = strip_prefix(path, vim.fn.getcwd())
  end
  return path
end

local copy_path_to_clipboard = function(path, with_line)
  if with_line then
    path = string.format("`%s` line %s", path, vim.fn.line("."))
  end
  print("Copied to clipboard: " .. path)
  vim.fn.setreg("+", path)
end

vim.keymap.set("n", "gW", utils.make_operator(function()
  local start_line, end_line = vim.fn.line( "'["), vim.fn.line("']")
  local textwidth = vim.bo.textwidth > 0 and vim.bo.textwidth or 88
  vim.cmd(start_line .. "," .. end_line .. "!fmt -w " .. textwidth)
  vim.cmd.update()
end), {desc = "format lines to 88 chars", expr = true})

nmap("<leader>cp", function()
  copy_path_to_clipboard(get_relative_path())
end, "[c]opy [p]ath of buffer to clipboard")
nmap("<leader>cP", function()
  copy_path_to_clipboard(vim.fn.expand("%:p"))
end, "[c]opy full [P]ath of buffer to clipboard")
nmap("<leader>c<c-p>", function()
  copy_path_to_clipboard(vim.fn.expand("%:t"))
end, "[c]opy basename of buffer to clipboard")

nmap("<leader>cl", function()
  copy_path_to_clipboard(get_relative_path(), true)
end, "[c]opy [p]ath of buffer to clipboard")
nmap("<leader>cL", function()
  copy_path_to_clipboard(vim.fn.expand("%:p"), true)
end, "[c]opy full [P]ath of buffer to clipboard")
nmap("<leader>c<c-l>", function()
  copy_path_to_clipboard(vim.fn.expand("%:t"), true)
end, "[c]opy basename of buffer to clipboard")

local v_copy_path_to_clipboard = function(path)
  vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes("<Esc>", false, true, true), "nx", false)
  local sel_start = vim.fn.line("'<")
  local sel_end = vim.fn.line("'>")
  local text = string.format("`%s` lines %s-%s", path, sel_start, sel_end)
  print("Copied to clipboard: " .. text)
  vim.fn.setreg("+", text)
end
vmap("<leader>cl", function()
  v_copy_path_to_clipboard(vim.fn.expand("%"))
end, "[c]opy path with [l]ine numbers to clipboard")
vmap("<leader>cL", function()
  v_copy_path_to_clipboard(vim.fn.expand("%:p"))
end, "[c]opy full path with [l]ine numbers to clipboard")
vmap("<leader>c<C-l>", function()
  v_copy_path_to_clipboard(vim.fn.expand("%:t"))
end, "[c]opy basename with [l]ine numbers to clipboard")

nmap("<BS>", "<Del>", "Delete the last digit when entering a number.")

nmap("<C-M-l>", "<cmd>lua vim.api.nvim_buf_clear_namespace(0, vim.api.nvim_create_namespace('nvim.multicursor'), 0, -1)<cr>", "Redraw the screen")

-- Make n and N behave the same regardless of previous search direction
vim.keymap.set({ "n" }, "n", "/<CR>", { silent = true, desc = "Search forward" })
vim.keymap.set({ "n" }, "N", "?<CR>", { silent = true, desc = "Search backward" })

-- LSP-related keymaps
nmap("<leader>lc", function()
  local active_clients = vim.lsp.get_clients()
  if next(active_clients) == nil then
    vim.notify("No active LSP client is available.")
    return
  end
  local lines = {}
  for _, client in ipairs(active_clients) do
    table.insert(lines, client.name .. " (id " .. tostring(client.id) .. "):")
    local capabilities_str = vim.inspect(client.server_capabilities)
    for line in capabilities_str:gmatch("[^\r\n]+") do
      table.insert(lines, line)
    end
    table.insert(lines, "") -- Add an empty line between clients
  end
  vim.api.nvim_command("new")
  vim.bo.buftype = "nofile"
  local buf = vim.api.nvim_get_current_buf()
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
  vim.keymap.set("n", "q", "<cmd>bwipeout<cr>", { buffer = buf })
end, "[l]ist LSP server [c]apabilities")

nmap("grf", vim.lsp.buf.format, "vim.lsp.buf.format()")
nmap("gD", "<cmd>normal! gd<cr>", "[g]o to local [D]efinition")
nmap("K", vim.lsp.buf.hover, "vim.lsp.buf.hover()")
imap("<C-k>", vim.lsp.buf.signature_help, "vim.lsp.buf.signature_help()")
nmap("<leader>lr", "<cmd>LspRestart<cr>", "Restart LSP")
nmap("<leader>ls", "<cmd>LspStop<cr>", "Stop LSP")

-- Tools mappings
vim.keymap.set("n", "<leader>Rr", "<cmd>!" .. utils.get_python_tool() .. " run ruff check<cr>", { desc = "Run ruff" })
vim.keymap.set("n", "<leader>RR", ":!" .. utils.get_python_tool() .. " run ruff check --fix", { desc = "Fix ruff errors" })
vim.keymap.set("n", "<leader>Rb", "<cmd>!" .. utils.get_python_tool() .. " run black .<cr>", { desc = "Run black" })
vim.keymap.set("n", "<leader>Rm", "<cmd>!" .. utils.get_python_tool() .. " run mypy .<cr>", { desc = "Run mypy" })
vim.keymap.set("n", "<leader>Rt", "<cmd>!" .. utils.get_python_tool() .. " run pytest<cr>", { desc = "Run pytest" })
vim.keymap.set("n", "<leader>RT", ":!" .. utils.get_python_tool() .. " run pytest ", { desc = "Populate cmd with pytest" })

local opts = {win={style="split", height=20}}

vim.keymap.set("n", "<leader>rr", function()
  Snacks.terminal(utils.get_python_tool() .. " run ruff check", opts)
  vim.cmd("wincmd p")
end, { desc = "Run ruff check" })
vim.keymap.set("n", "<leader>rR", function()
  Snacks.terminal(utils.get_python_tool() .. " run ruff check --fix", opts)
  vim.cmd("wincmd p")
end, { desc = "Run ruff check --fix" })
vim.keymap.set("n", "<leader>rb", function()
  Snacks.terminal(utils.get_python_tool() .. " run black .", opts)
  vim.cmd("wincmd p")
end, { desc = "Run ruff check --fix" })
vim.keymap.set("n", "<leader>rm", function()
  Snacks.terminal(utils.get_python_tool() .. " run mypy", opts)
  vim.cmd("wincmd p")
end, { desc = "Run mypy" })
vim.keymap.set("n", "<leader>rt", function()
  Snacks.terminal(utils.get_python_tool() .. " run pytest", opts)
  vim.cmd("wincmd p")
end, { desc = "Run pytest" })
vim.keymap.set("n", "<leader>rp", function()
  Snacks.terminal(utils.get_python_tool() .. " run pre-commit run", opts)
  vim.cmd("wincmd p")
end, { desc = "Run pre-commmit" })

-- Remaps by ThePrimeagen
vim.keymap.set("x", "<leader>p", [["_dP]], { desc = "Visual mode paste without losing register" })
vim.keymap.set({ "n", "v" }, "<leader>y", [["+y]], { desc = "Copy to system clipboard" })
nmap("<leader>Y", [["+y$]], "Copy cursor->EOL to system clipboard")
vim.keymap.set({ "n", "v" }, "<leader>d", [["_d]], { desc = "Delete to blackhole register" })
vim.keymap.set("n", "<leader>cx", "<cmd>!chmod +x %<cr>", { silent = true, desc = "Make current file executable" })
nmap("<C-g><C-s>", "<cmd>silent !tmux neww tmux-sessionizer<cr>", "Create tmux [s]ession or attach to one")

-- Adjust textwidth
nmap("<leader>w0", "<cmd>setlocal textwidth=0<cr>", "Set local text[w]idth to [0]")
nmap("<leader>w7", "<cmd>setlocal textwidth=72<cr>", "Set local text[w]idth to [7]2")
nmap("<leader>w*", "<cmd>setlocal textwidth=80<cr>", "Set local text[w]idth to [8]0")
nmap("<leader>w8", "<cmd>setlocal textwidth=88<cr>", "Set local text[w]idth to [8]8")
nmap("<leader>w9", "<cmd>setlocal textwidth=90<cr>", "Set local text[w]idth to [9]0")
nmap("<leader>w1", "<cmd>setlocal textwidth=100<cr>", "Set local text[w]idth to [1]00")

-- Diagnostic keymaps
if vim.fn.has("nvim-0.10") ~= 1 then
  nmap("[d", vim.diagnostic.jump, "Go to previous diagnostic message")
  nmap("]d", function()
    vim.diagnostic.jump({ count = -1 })
  end, "Go to next diagnostic message")
  nmap("<leader>do", vim.diagnostic.open_float, "Open floating diagnostic message")
end
nmap("<leader>ds", vim.diagnostic.show, "Show diagnostic message")

nmap("\\v", function()
  local config = vim.diagnostic.config() or {}
  local virtual_lines = not config.virtual_lines
  vim.diagnostic.config({ virtual_lines = virtual_lines })
end, "Toggle virtual_lines for diagnostics")

-- Keymaps for easier work with messages
nmap("<leader>mv", "<cmd>messages<cr>", "[m]essages [v]iew")
nmap("<leader>mc", "<cmd>messages clear<cr>", "[m]essages [c]lear")
nmap("<leader>mt", function()
  vim.cmd.tabnew()
  vim.cmd("put =execute('messages')")
end, "Open [m]essages in new [t]ab")

vim.keymap.set({"o", "x"}, "O", function()
  local small = require("various-textobjs.config.config").config.forwardLooking.small
  local core = require("various-textobjs.charwise-core")
  local row, _, endCol = core.getTextobjPos("().([[{(])", "inner", small)
  core.selectFromCursorTo({ row, endCol }, small)
end, {desc = "toNextOpeningBracket textobj"})
