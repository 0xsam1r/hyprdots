-- Neovim 0.11+ ships default `gr*` maps (grr, gra, grn, gri, grt, grx).
-- Remove them so my own `gr` does not wait for another key.
for _, lhs in ipairs({ "grr", "gra", "grn", "gri", "grt", "grx" }) do
  pcall(vim.keymap.del, { "n", "x" }, lhs)
  pcall(vim.keymap.del, "n", lhs)
end
