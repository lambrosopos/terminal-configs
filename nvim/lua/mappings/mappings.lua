require "mappings.nvchad_mappings"

-- add yours here

local map = vim.keymap.set

-- General
map("n", ";", ":", { desc = "CMD enter command mode" })
map("i", "jk", "<ESC>")

map({ "n", "i", "v" }, "<C-s>", "<cmd> w <cr>")

map( "n", "<leader>wo", "<CMD> only <CR>", { desc = "Remove all pane except current" })

-- Git Related Commands
map("n", "<leader>go", "<CMD> tab Git <CR>", { desc = "Open vim-fugitive Git Window" })
map("n", "<leader>gb", "<CMD> Gitsigns toggle_current_line_blame <CR>", { desc = "Toggle Git Blame line" })

-- NavBuddy
map("n", "<leader>nb", "<CMD> Navbuddy <CR>", { desc = "Open Nvim Navbuddy" })

-- Copilot
map('i', '<C-f>', 'copilot#Accept("\\<CR>")', {
  expr = true,
  replace_keycodes = false
})

-- Claude Code
map('n', '<leader>cc', '<CMD>ClaudeCode<CR>', { desc = 'Toggle Claude Code' })

-- Kiro
map('n', '<leader>kk', function()
  -- KiroBuffer errors ("File not readable") if the current buffer is a
  -- directory listing (e.g. netrw from `nvim <folder>`) instead of a file,
  -- since it can't attach it as context. Fall back to an empty buffer so it
  -- just opens Kiro without file context instead of failing.
  if vim.bo.buftype ~= '' or vim.fn.isdirectory(vim.fn.expand('%')) == 1 then
    vim.cmd('enew')
  end
  vim.cmd('KiroBuffer')
end, { desc = 'Toggle Kiro chat' })


