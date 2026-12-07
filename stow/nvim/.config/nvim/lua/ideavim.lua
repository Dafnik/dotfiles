local fzf = require("fzf-lua")

local function map(mode, keys, action, desc)
  vim.keymap.set(mode, keys, action, { desc = desc, silent = true })
end

local function project_root()
  return vim.fs.root(0, { ".git", "angular.json" }) or vim.fn.getcwd()
end

local function jump_method(direction)
  local buf = vim.api.nvim_get_current_buf()
  local count = vim.v.count1
  if #vim.lsp.get_clients({ bufnr = buf, method = "textDocument/documentSymbol" }) == 0 then
    local motion = direction < 0 and "[m" or "]m"
    vim.cmd.normal({ args = { count .. motion }, bang = true })
    return
  end

  local win = vim.api.nvim_get_current_win()
  local cursor = vim.api.nvim_win_get_cursor(win)
  vim.lsp.buf.document_symbol({ on_list = function(list)
    if vim.api.nvim_get_current_win() ~= win or vim.api.nvim_win_get_buf(win) ~= buf
      or not vim.deep_equal(vim.api.nvim_win_get_cursor(win), cursor) then
      return
    end

    local methods = {}
    for _, item in ipairs(list.items) do
      if item.kind == "Method" or item.kind == "Function" or item.kind == "Constructor" then
        local delta = item.lnum - cursor[1]
        if delta * direction > 0 then
          methods[#methods + 1] = item
        end
      end
    end
    table.sort(methods, function(a, b)
      return a.lnum * direction < b.lnum * direction
    end)

    local target = methods[count]
    if target then
      vim.cmd.normal({ args = { "m'" }, bang = true })
      vim.api.nvim_win_set_cursor(win, { target.lnum, target.col - 1 })
      vim.cmd.normal({ args = { "zv" }, bang = true })
    end
  end })
end

local function angular_generate()
  local root = vim.fs.root(0, "angular.json") or vim.fs.root(vim.fn.getcwd(), "angular.json")
  if not root then
    vim.notify("Open a file in an Angular workspace first.", vim.log.levels.WARN)
    return
  end

  local ng = vim.fs.joinpath(root, "node_modules", ".bin", "ng")
  if vim.fn.executable(ng) == 0 then
    ng = vim.fn.exepath("ng")
  end
  if ng == "" then
    vim.notify("Install Angular CLI in the workspace or put ng on PATH.", vim.log.levels.WARN)
    return
  end

  vim.ui.input({ prompt = "Angular generate (schematic and arguments): " }, function(input)
    local args = vim.split(input or "", "%s+", { trimempty = true })
    if #args == 0 then
      return
    end
    vim.cmd.new()
    vim.fn.jobstart(vim.list_extend({ ng, "generate" }, args), { term = true, cwd = root })
  end)
end

local function scratch_file()
  vim.ui.input({ prompt = "Scratch filename: ", default = "scratch.txt" }, function(name)
    if not name or name == "" then
      return
    end
    if name:find("[/\\]") or name == "." or name == ".." then
      vim.notify("Enter a filename without a directory.", vim.log.levels.WARN)
      return
    end

    local dir = vim.fs.joinpath(vim.fn.stdpath("data"), "scratch")
    vim.fn.mkdir(dir, "p", tonumber("700", 8))
    vim.cmd.edit({ args = { vim.fs.joinpath(dir, name) }, magic = { file = false } })
  end)
end

local function fullscreen()
  if vim.g.neovide then
    vim.g.neovide_fullscreen = not vim.g.neovide_fullscreen
  elseif vim.env.TMUX_PANE then
    vim.system({ "tmux", "resize-pane", "-Z", "-t", vim.env.TMUX_PANE }, {}, vim.schedule_wrap(function(result)
      if result.code ~= 0 then
        vim.notify(vim.trim(result.stderr), vim.log.levels.WARN)
      end
    end))
  else
    vim.notify("Use your terminal's fullscreen shortcut.")
  end
end

local function refactor(...)
  local patterns = { ... }
  return function()
    vim.lsp.buf.code_action({
      context = { only = { "refactor" } },
      filter = function(action)
        return vim.iter(patterns):any(function(pattern)
          return action.title:lower():find(pattern) ~= nil
        end)
      end,
    })
  end
end

map("n", "<Esc>", "<Cmd>nohlsearch<CR><Esc>", "Clear search highlighting")
map("i", "jk", "<Esc>", "Exit insert mode")
map("n", "<A-n>", "<Cmd>bnext<CR>", "Next file tab")
map("n", "<C-n>", "<Cmd>bnext<CR>", "Next file tab")
map("n", "<A-p>", "<Cmd>bprevious<CR>", "Previous file tab")
map("n", "<C-p>", "<Cmd>bprevious<CR>", "Previous file tab")
map("n", "<A-h>", "<C-w>h", "Focus left split")
map("n", "<A-j>", "<C-w>j", "Focus split below")
map("n", "<A-k>", "<C-w>k", "Focus split above")
map("n", "<A-l>", "<C-w>l", "Focus right split")
map("n", "[[", function() jump_method(-1) end, "Previous method")
map("n", "]]", function() jump_method(1) end, "Next method")
map("x", "<", "<gv", "Indent selection left")
map("x", ">", ">gv", "Indent selection right")
map("x", "<C-j>", ":move '>+1<CR>gv=gv", "Move selection down")
map("x", "<C-k>", ":move '<-2<CR>gv=gv", "Move selection up")
map("n", "qj", "@q", "Run macro in register q")

vim.keymap.set("n", "<leader>c", "gcc", { remap = true, desc = "Toggle line comment" })
vim.keymap.set("x", "<leader>c", "gc", { remap = true, desc = "Toggle comments in selection" })
map("n", "<leader>x", "<Cmd>NERDTreeToggle<CR>", "Toggle NERDTree")
map("n", "<leader>ag", angular_generate, "Angular CLI generate")
map("n", "<leader>zc", "zM", "Close all folds")
map("n", "<leader>zo", "zR", "Open all folds")
map("n", "<leader>wv", "<Cmd>vsplit<CR>", "Split vertically")
map("n", "<leader>wh", "<Cmd>split<CR>", "Split horizontally")
map("n", "<leader>wu", "<Cmd>only<CR>", "Keep only current split")
map("n", "<leader>wm", "<C-w>x", "Exchange with adjacent split")
map("n", "<leader>dd", function()
  require("zen-mode").toggle({ window = { width = 1 } })
end, "Toggle distraction-free mode")
map("n", "<leader>dz", "<Cmd>ZenMode<CR>", "Toggle centered Zen mode")
map("n", "<leader>df", fullscreen, "Toggle fullscreen")
map({ "n", "x" }, "<leader>am", vim.lsp.buf.code_action, "Code actions")

map("n", "<leader>ff", function() fzf.files({ cwd = project_root() }) end, "Find project files")
map("n", "<leader>fr", fzf.oldfiles, "Recent files")
map("n", "<leader><leader>", fzf.oldfiles, "Recent files")
map("n", "<leader>fi", function() fzf.live_grep({ cwd = project_root() }) end, "Find in project")
map("n", "<leader>fl", fzf.jumps, "Recent jump locations")
map("n", "<leader>fs", scratch_file, "Open scratch file")
map("n", "<leader>q", function() require("mini.bufremove").delete() end, "Close file tab")

map("n", "<leader>rn", vim.lsp.buf.rename, "Rename symbol")
map({ "n", "x" }, "<leader>rm", refactor("extract.*method", "extract.*function"), "Extract method")
map({ "n", "x" }, "<leader>rv", refactor("variable", "constant", "extract.*let"), "Introduce variable")
map({ "n", "x" }, "<leader>rf", refactor("field", "property"), "Introduce field")
map({ "n", "x" }, "<leader>rs", refactor("signature"), "Change signature")
map({ "n", "x" }, "<leader>rr", function()
  vim.lsp.buf.code_action({ context = { only = { "refactor" } } })
end, "Refactoring actions")

map("n", "<leader>gd", vim.lsp.buf.definition, "Go to definition")
map("n", "<leader>gy", vim.lsp.buf.type_definition, "Go to type definition")
map("n", "<leader>gi", vim.lsp.buf.implementation, "Go to implementation")
map("n", "<leader>gu", fzf.lsp_references, "Show usages")
map("n", "<leader>gt", function()
  local name = vim.fn.expand("%:t:r")
  local stem = name:gsub("%.spec$", ""):gsub("%.test$", ""):gsub("Tests?$", "")
  local query = stem ~= name and stem or vim.trim(stem .. " test | spec")
  fzf.files({ cwd = project_root(), query = query })
end, "Find related test or source file")
map("n", "<leader>gb", "<C-o>", "Go back")
map("n", "<leader>gf", "<C-i>", "Go forward")

map("n", "<leader>gc", "<Cmd>Git commit<CR>", "Git commit")
map("n", "<leader>gs", "<Cmd>Git<CR>", "Git status")
map("n", "<leader>gg", function() fzf.git_branches({ cwd = project_root() }) end, "Git branches")
map("n", "<leader>en", function()
  vim.diagnostic.jump({ count = 1, severity = vim.diagnostic.severity.ERROR })
end, "Next error")
map("n", "<leader>ep", function()
  vim.diagnostic.jump({ count = -1, severity = vim.diagnostic.severity.ERROR })
end, "Previous error")
map("n", "<leader>jt", "/template:<CR>", "Go to Angular template")
map("n", "<leader>js", "/styles:<CR>", "Go to Angular styles")
map("n", "<leader>jc", "/export class<CR>", "Go to exported class")
