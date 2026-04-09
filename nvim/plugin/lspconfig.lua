-- https://neovim.io/doc/user/lsp.html
-- https://github.com/neovim/nvim-lspconfig/blob/master/doc/server_configurations.md

vim.lsp.set_log_level("error")

-- Set up completion using nvim_cmp with LSP source
local capabilities = require('cmp_nvim_lsp').default_capabilities(
  vim.lsp.protocol.make_client_capabilities()
)

capabilities.textDocument.foldingRange = {
  dynamicRegistration = false,
  lineFoldingOnly = true,
}

vim.lsp.config('clangd', {
  capabilities = {
    offsetEncoding = 'utf-16',
  },
})

vim.lsp.config('rust_analyzer', {
  capabilities = capabilities,
  settings = {
    ["rust-analyzer"] = {
      assist = {
        importGranularity = "module",
        importPrefix = "by_self",
      },
      cargo = {
        loadOutDirsFromCheck = true,
      },
      procMacro = {
        enable = true,
      },
    },
  },
})

-- python
vim.lsp.config('pyright', {
  capabilities = capabilities,
  settings = {
    python = {
      analysis = {
        autoSearchPaths = true,
        diagnosticMode = "workspace",
        useLibraryCodeForTypes = true,
      },
    },
  },
})

vim.lsp.config('lua_ls', {
  settings = {
    Lua = {
      diagnostics = {
        -- Get the language server to recognize the `vim` global
        globals = { 'vim' },
      },
      workspace = {
        -- Make the server aware of Neovim runtime files
        library = vim.api.nvim_get_runtime_file("", true),
        checkThirdParty = false
      },
    },
  },
})

vim.lsp.config('denols', {
  capabilities = capabilities,
  root_markers = { "deno.json", "deno.jsonc" },
})

vim.lsp.config('ts_ls', {
  init_options = {
    preferences = { disableSuggestions = true },
  },
  cmd = { "typescript-language-server", "--stdio" },
  capabilities = capabilities,
  root_markers = { "package.json" },
  single_file_support = false,
})

vim.lsp.config('eslint', {
  capabilities = capabilities,
})

local function get_typescript_server_path(root_dir)
  local found_ts = ''
  local function check_dir(path)
    found_ts = vim.fs.joinpath(path, 'node_modules', 'typescript', 'lib')
    if vim.uv.fs_stat(found_ts) then
      return path
    end
  end

  for dir in vim.fs.parents(root_dir) do
    if check_dir(dir) then
      return found_ts
    end
  end
  -- Also check root_dir itself
  if check_dir(root_dir) then
    return found_ts
  end

  local global_ts = vim.env.TYPESCRIPT_PATH

  if global_ts == '' or global_ts == nil then
    vim.notify(
      'Could not find typescript folder. Please set $TYPESCRIPT_PATH to the location of the typescript folder or install typescript in project locally. Typescript is required to enable vue-language-server.',
      vim.log.levels.WARN
    )
    return ''
  end
  return vim.fs.joinpath(global_ts, 'lib')
end

-- Vue.js
vim.lsp.config('volar', {
  capabilities = capabilities,
  on_new_config = function(new_config, new_root_dir)
    new_config.init_options.typescript.tsdk = get_typescript_server_path(new_root_dir)
  end,
})

-- Angular
vim.lsp.config('angularls', {
  capabilities = capabilities,
  autostart = false,
})

-- Prisma
vim.lsp.config('prismals', {
  capabilities = capabilities,
  root_markers = { "schema.prisma", ".git" },
})

vim.lsp.config('emmet_ls', {
  filetypes = { 'html', 'react', 'typescriptreact', 'javascriptreact', 'vue', 'css', 'sass', 'scss', 'less' },
  init_options = {
    html = {
      options = {
        -- For possible options, see: https://github.com/emmetio/emmet/blob/master/src/config.ts#L79-L267
        ["bem.enabled"] = true,
      },
    },
  },
  autostart = false,
})

vim.lsp.config('html', { capabilities = capabilities })

-- css
vim.lsp.config('cssls', {
  capabilities = capabilities,
  settings = {
    css = {
      validate = true,
      lint = {
        unknownAtRules = "ignore",
      },
    },
    scss = {
      validate = true,
      lint = {
        unknownAtRules = "ignore",
      },
    },
    less = {
      validate = true,
      lint = {
        unknownAtRules = "ignore",
      },
    },
  },
})

vim.lsp.config('tailwindcss', {
  autostart = true,
  settings = {
    tailwindCSS = {
      experimental = {
        classRegex = {
          { "cva\\(([^)]*)\\)", "[\"'`]([^\"'`]*).*?[\"'`]" },
          { "cx\\(([^)]*)\\)",  "(?:'|\"|`)([^']*)(?:'|\"|`)" }
        },
      },
    },
  },
})

-- Enable all configured servers
vim.lsp.enable({
  'clangd',
  'rust_analyzer',
  'pyright',
  'lua_ls',
  'denols',
  'ts_ls',
  'eslint',
  'volar',
  'angularls',
  'prismals',
  'emmet_ls',
  'html',
  'cssls',
  'tailwindcss',
})

vim.lsp.handlers["textDocument/publishDiagnostics"] = vim.lsp.with(
  vim.lsp.diagnostic.on_publish_diagnostics, {
    underline = true,
    update_in_insert = false,
    virtual_text = { spacing = 4, prefix = "●" },
    severity_sort = true,
  })

-- Diagnostic symbols in the sign column (gutter)
local signs = { Error = " ", Warn = " ", Hint = " ", Info = " " }
for type, icon in pairs(signs) do
  local hl = "DiagnosticSign" .. type
  vim.fn.sign_define(hl, { text = icon, texthl = hl, numhl = "" })
end

vim.diagnostic.config({
  virtual_text = {
    prefix = '●'
  },
  update_in_insert = true,
  float = {
    source = "always", -- Or "if_many"
  },
})

-- Keymaps
vim.keymap.set('n', '<Leader>fm', function()
  vim.lsp.buf.format({ timeout_ms = 2000 })
end)
