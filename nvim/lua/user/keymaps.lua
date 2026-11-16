local keymap = vim.keymap.set
local opts = { noremap = true, silent = true }

-- Modes
--   normal_mode = "n",
--   insert_mode = "i",
--   visual_mode = "v",
--   visual_block_mode = "x",
--   term_mode = "t",
--   command_mode = "c",

keymap("n", ",", "", opts)
vim.g.mapleader = ","
vim.g.maplocalleader = ","

keymap("n", "<C-Space>", "<cmd>WhichKey \\<space><cr>", opts)
keymap("n", "<C-i>", "<C-i>", opts)

-- Press jk fast to exit insert mode
keymap("i", "jj", "<ESC>", opts)

-- Toggle between latest buffers
keymap("n", "<Space>", ":e#<CR>", opts)

-- Better window navigation
keymap("n", "<m-h>", "<C-w>h", opts)
keymap("n", "<m-j>", "<C-w>j", opts)
keymap("n", "<m-k>", "<C-w>k", opts)
keymap("n", "<m-l>", "<C-w>l", opts)
keymap("n", "<m-tab>", "<c-6>", opts)

keymap("n", "n", "nzz", opts)
keymap("n", "N", "Nzz", opts)
keymap("n", "*", "*zz", opts)
keymap("n", "#", "#zz", opts)
keymap("n", "g*", "g*zz", opts)
keymap("n", "g#", "g#zz", opts)

-- Resize with arrows
keymap("n", "<C-Up>", ":resize -2<CR>", opts)
keymap("n", "<C-Down>", ":resize +2<CR>", opts)
keymap("n", "<C-Left>", ":vertical resize -2<CR>", opts)
keymap("n", "<C-Right>", ":vertical resize +2<CR>", opts)

-- Navigate buffers
keymap("n", "<S-l>", ":bnext<CR>", opts)
keymap("n", "<S-h>", ":bprevious<CR>", opts)

-- Move text up and down
keymap("n", "<A-j>", "<Esc>:m .+1<CR>==gi", opts)
keymap("n", "<A-k>", "<Esc>:m .-2<CR>==gi", opts)

-- Stay in indent mode
keymap("v", "<", "<gv", opts)
keymap("v", ">", ">gv", opts)

keymap("x", "p", [["_dP]])

-- Don't clobber the clipboard (clipboard=unnamedplus) when changing/deleting.
-- These send the removed text to the black hole register "_ instead.
-- Visual mode: c, d, x, s, <BS>, <Del>
for _, key in ipairs { "c", "d", "x", "s" } do
  keymap("x", key, '"_' .. key, opts)
end
keymap("x", "<BS>", '"_d', opts)
keymap("x", "<Del>", '"_d', opts)
-- Normal mode: c/C/s/S/x/X. `d`, `dd` and `D` still cut to the clipboard.
for _, key in ipairs { "c", "C", "s", "S", "x", "X" } do
  keymap("n", key, '"_' .. key, opts)
end
-- Explicit "cut" when you actually want the text in the clipboard.
keymap({ "n", "x" }, "<leader>d", "d", { noremap = true, silent = true, desc = "Cut (to clipboard)" })
keymap({ "n", "x" }, "<leader>c", "c", { noremap = true, silent = true, desc = "Change (cut to clipboard)" })

-- Cmd+C / Cmd+X. Ghostty forwards super+c/x to the terminal when it has no
-- selection of its own, and Neovim falls back to plain `c`/`x` for an unmapped
-- <D-…> key. Without these, Cmd+C in visual mode would *change* the selection.
keymap("x", "<D-c>", '"+y', { noremap = true, silent = true, desc = "Copy to clipboard" })
keymap("x", "<D-x>", '"+d', { noremap = true, silent = true, desc = "Cut to clipboard" })
-- Outside visual mode: do nothing, instead of starting the `c` operator or
-- inserting a literal "<D-c>".
keymap({ "n", "i" }, "<D-c>", "<Nop>", opts)
keymap({ "n", "i" }, "<D-x>", "<Nop>", opts)

vim.cmd [[:amenu 10.100 mousemenu.Goto\ Definition <cmd>lua vim.lsp.buf.definition()<CR>]]
vim.cmd [[:amenu 10.110 mousemenu.References <cmd>lua vim.lsp.buf.references()<CR>]]
-- vim.cmd [[:amenu 10.120 mousemenu.-sep- *]]

vim.keymap.set("n", "<RightMouse>", "<cmd>:popup mousemenu<CR>")
vim.keymap.set("n", "<Tab>", "<cmd>:popup mousemenu<CR>")
