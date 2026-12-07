vim.g.mapleader = " "

vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.scrolloff = 10
vim.opt.showmode = true
vim.opt.showcmd = true
vim.opt.smartcase = true
vim.opt.ignorecase = true
vim.opt.incsearch = true
vim.opt.hlsearch = true
vim.opt.visualbell = true
vim.opt.clipboard = "unnamedplus"
vim.opt.foldmethod = "indent"
vim.opt.foldlevelstart = 99
vim.opt.splitbelow = true
vim.opt.splitright = true

vim.api.nvim_create_autocmd("TextYankPost", {
  desc = "Highlight yanked text",
  callback = function()
    vim.hl.on_yank()
  end,
})

vim.pack.add({
  "https://github.com/folke/zen-mode.nvim",
  "https://github.com/ibhagwan/fzf-lua",
  "https://github.com/justinmk/vim-sneak",
  "https://github.com/neovim/nvim-lspconfig",
  "https://github.com/nvim-mini/mini.nvim",
  "https://github.com/preservim/nerdtree",
  "https://github.com/tpope/vim-fugitive",
  "https://github.com/tpope/vim-surround",
}, { confirm = false })

require("mini.tabline").setup({ show_icons = false })
require("fzf-lua").register_ui_select()

local kotlin = vim.fn.exepath("kotlin-lsp")
if kotlin ~= "" then
  vim.lsp.config("kotlin_lsp", { cmd = { kotlin, "--stdio" } })
  vim.lsp.enable("kotlin_lsp")
end

local language_servers = {
  angularls = "ngserver",
  lua_ls = "lua-language-server",
}
for name, executable in pairs(language_servers) do
  if vim.fn.executable(executable) == 1 then
    vim.lsp.enable(name)
  end
end

local tsc = vim.fn.exepath("tsc")
local version = tsc ~= "" and vim.version.parse(vim.system({ tsc, "--version" }, { text = true }):wait().stdout or "")
if vim.fn.executable("tsgo") == 1 or (version and version.major >= 7) then
  vim.lsp.enable("tsc")
elseif vim.fn.executable("typescript-language-server") == 1 then
  vim.lsp.enable("ts_ls")
end

require("ideavim")
