-- Bend 2 language support: syntax, completion, diagnostics, proof checking.
-- Commands: :Bend2Help, :Bend2Check, :Bend2Proofs, :Bend2CheckWorkspace
-- Loaded at startup (not lazily): the plugin itself registers the .bend filetype.
return {
  'nuxyel/bend2-nvim',
  version = '^1.0.0',
  config = function()
    -- bend2-nvim v1.0.0 calls vim.fs.is_absolute, which Neovim doesn't provide;
    -- without this it crashes whenever the compiler reports an error.
    if not vim.fs.is_absolute then
      vim.fs.is_absolute = function(path)
        return path:sub(1, 1) == '/'
      end
    end
    require('bend2').setup()
  end,
}
