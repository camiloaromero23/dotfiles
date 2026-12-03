-- SPEC.md 4.4: bullets.vim continues and renumbers list items in the three filetypes this step
-- names. vim.pack records the revision (1.1).
vim.pack.add { { src = "https://github.com/bullets-vim/bullets.vim" } }

-- SPEC.md 4.4: the filetypes are listed rather than inherited, so continuation is on in exactly
-- markdown, text and gitcommit -- the plugin's default is already these three, and the list records
-- the decision here instead of leaving it to that default. Renumbering is the plugin's
-- `renumber_on_change` and is on, so an insertion mid-list renumbers the items after it.
vim.g.bullets_enabled_file_types = { "markdown", "text", "gitcommit" }
vim.g.bullets_renumber_on_change = 1
