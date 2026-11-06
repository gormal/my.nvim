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

    -- bend2-nvim v1.0.0's quick parser puts laws and defs in one namespace, so
    -- every proof (a def named after its law) gets a false "Duplicate
    -- declaration" error. Drop that error when a name has exactly one law and
    -- one def; real duplicates (two defs, two laws) are still reported.
    local parser = require 'bend2.parser'
    local parse = parser.parse
    parser.parse = function(source, file)
      local result = parse(source, file)
      local counts = {}
      for line in (source .. '\n'):gmatch '([^\n]*)\n' do
        local keyword, name = line:match '^%s*([a-z]+)%s+([%w_.]+)'
        if keyword == 'public' or keyword == 'private' then
          keyword, name = line:match '^%s*%a+%s+([a-z]+)%s+([%w_.]+)'
        end
        if keyword == 'law' or keyword == 'def' then
          counts[name] = counts[name] or { law = 0, def = 0 }
          counts[name][keyword] = counts[name][keyword] + 1
        end
      end
      result.diagnostics = vim.tbl_filter(function(d)
        local name = d.source == 'bend2-parser' and d.message:match "^Duplicate declaration '(.+)'%.$"
        local c = name and counts[name]
        return not (c and c.law == 1 and c.def == 1)
      end, result.diagnostics)
      return result
    end

    require('bend2').setup()
  end,
}
