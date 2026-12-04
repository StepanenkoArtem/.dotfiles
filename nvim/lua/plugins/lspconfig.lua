-- Virtual lines never wrap (extmark virt_lines can only be truncated or scrolled), but the handler
-- draws every "\n"-separated line of a message as its own virtual line. So wrap the message here.
local VIRTUAL_LINE_PREFIX_WIDTH = 6 -- "└──── " drawn before the message

local function wrap_diagnostic(diagnostic)
  local win = vim.api.nvim_get_current_win()
  local textoff = vim.fn.getwininfo(win)[1].textoff
  local width = vim.api.nvim_win_get_width(win) - textoff - diagnostic.col - VIRTUAL_LINE_PREFIX_WIDTH - 1
  width = math.max(width, 20)

  local lines = {}
  for _, paragraph in ipairs(vim.split(diagnostic.message, "\n", { trimempty = true })) do
    local line = ""
    for word in paragraph:gmatch("%S+") do
      if line ~= "" and vim.fn.strdisplaywidth(line .. " " .. word) > width then
        table.insert(lines, line)
        line = word
      else
        line = line == "" and word or (line .. " " .. word)
      end
    end
    table.insert(lines, line)
  end
  return table.concat(lines, "\n")
end

return {
  {
    "neovim/nvim-lspconfig",
    event = "LazyFile",
    opts = {
      inlay_hints = {
        enabled = true,
      },
      codelens = {
        enabled = false,
      },
      diagnostics = {
        underline = true,
        virtual_text = false,
        virtual_lines = { current_line = true, format = wrap_diagnostic },
        float = {
          border = "rounded",
        },
        severity_sort = true,
      },

      servers = {
        pyright = {
          settings = {
            python = {
              analysis = {
                -- Let ruff handle these
                ignore = { "*" },
                typeCheckingMode = "basic",
                diagnosticSeverityOverrides = {
                  reportUnusedVariable = "none",
                  reportUnusedImport = "none",
                },
              },
            },
          },
        },
        kotlin_language_server = {},
        -- https://github.com/typescript-language-server/typescript-language-server/pull/218
        -- https://github.com/microsoft/TypeScript/issues/13270
        tsserver = {
          settings = {
            tsserver = {
              -- codeLens = {
              --   enable = true,
              -- },
              init_options = {
                preferences = {
                  quoteStyle = "single",
                  includeInlayParameterNameHints = "all",
                  includeInlayParameterNameHintsWhenArgumentMatchesName = true,
                  includeInlayFunctionParameterTypeHints = true,
                  includeInlayVariableTypeHints = true,
                  includeInlayPropertyDeclarationTypeHints = true,
                  includeInlayFunctionLikeReturnTypeHints = true,
                  includeInlayEnumMemberValueHints = true,
                  importModuleSpecifierPreference = "non-relative",
                },
              },
            },
          },
        },
        html = {
          filetypes = { "html", "blade" },
        },
        bashls = {},
        nginx_language_server = {},
        lemminx = {},
        -- phpactor = {
        --   filetypes = { "php", "blade" },
        -- },
        ltex = {
          settings = {
            ltex = {
              language = "ua-UA",
            },
          },
        },
        ruby_lsp = {
          mason = false,
          cmd = (function()
            local dir = vim.fn.systemlist("mise where ruby")[1] .. "/bin"
            return { dir .. "/ruby", dir .. "/ruby-lsp" }
          end)(),
        },
        -- solargraph = {
        --   mason = true,
        --   enabled = true,
        -- },
        rubocop = {
          cmd = { "rubocop", "--lsp" },
          flags = {
            debounce_text_changes = 5000, -- Increased debounce for large codebase
          },
          settings = {
            -- Enable caching for better performance
            cache = true,
            -- Use parallel processing
            parallel = true,
          },
          -- Only activate for reasonably sized files
          filetypes = { "ruby" },
          root_dir = function(fname)
            return require("lspconfig.util").root_pattern(".rubocop.yml", "Gemfile")(fname)
          end,
        },
        ansiblels = {
          settings = {
            ansible = {
              validation = {
                lint = { enabled = true },
              },
            },
          },
        },
        rust_analyzer = { enabled = false },
        -- formatting is done by conform; the mason npm package also often ships without its native binding
        oxfmt = { enabled = false },
        ruff = {
          cmd_env = { RUFF_TRACE = "messages" },
          init_options = {
            settings = {
              logLevel = "error",
              -- Ruff will use the configuration from ruff.toml in the project
              -- No need to specify args here - it will read from the config file
              lint = {
                enable = true,
                preview = true,
              },
              format = {
                preview = true,
              },
              -- Enable organizing imports
              organizeImports = true,
              -- Enable fix all
              fixAll = true,
            },
          },
          capabilities = {
            -- Enable hover for diagnostic info
            hoverProvider = true,
          },
          keys = {
            {
              "<leader>co",
              LazyVim.lsp.action["source.organizeImports"],
              desc = "Organize Imports",
            },
          },
        },
        ruff_lsp = {
          keys = {
            {
              "<leader>co",
              LazyVim.lsp.action["source.organizeImports"],
              desc = "Organize Imports",
            },
          },
        },
        taplo = {
          keys = {
            {
              "K",
              function()
                if vim.fn.expand("%:t") == "Cargo.toml" and require("crates").popup_available() then
                  require("crates").show_popup()
                else
                  vim.lsp.buf.hover()
                end
              end,
              desc = "Show Crate Documentation",
            },
          },
        },
      },
      setup = {
        ["ruff"] = function()
          vim.api.nvim_create_autocmd("LspAttach", {
            callback = function(args)
              local client = vim.lsp.get_client_by_id(args.data.client_id)
              if client and client.name == "ruff" then
                client.server_capabilities.hoverProvider = true
                client.server_capabilities.codeActionProvider = true
                client.server_capabilities.documentFormattingProvider = true
              end
            end,
          })
        end,
      },
    },
  },
}
