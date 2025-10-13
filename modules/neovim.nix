{ config, pkgs, ... }:
let
  mirodark = pkgs.vimUtils.buildVimPlugin {
    name = "mirodark";
    src = pkgs.fetchFromGitHub {
      owner = "djjcast";
      repo = "mirodark";
      rev = "master";
      sha256 = "wmUzq8H+5lWZ+K9FDUSg77mRyI0qrsePdlMaxjCdyqM=";
    };
  };

  neotex = pkgs.vimUtils.buildVimPlugin {
    name = "neotex";
    src = pkgs.fetchFromGitHub {
      owner = "donRaphaco";
      repo = "neotex";
      rev = "master";
      sha256 = "sha256-Yd84lN3QoVmzByMq13fqGkPuArBE//HOnz1muLiEIII=";
    };
  };

  fzf = pkgs.vimUtils.buildVimPlugin {
    name = "fzf";
    src = pkgs.fetchFromGitHub {
      owner = "junegunn";
      repo = "fzf.vim";
      rev = "master";
      sha256 = "sha256-aZ5pdUt/JMXauvwrL/of8yRV60Qdxyi64VVgtgVNCGk=";
    };
  };
in
{
  home-manager.users.kg = { pkgs, ... }: {
    programs.neovim = {
      enable = true;
      plugins = with pkgs.vimPlugins; [
        nvim-cmp cmp-nvim-lsp cmp-buffer cmp-path cmp_luasnip luasnip friendly-snippets
        nvim-lspconfig nvim-dap nvim-dap-ui
        vim-monokai mirodark lualine-nvim nvim-tree-lua fzf neotex vim-cool
      ];

      extraLuaConfig = ''
        -- ==================== SNIPPETS ====================
        require("luasnip.loaders.from_vscode").lazy_load()

        -- ==================== CMP SETUP ====================
        local cmp = require("cmp")
        local luasnip = require("luasnip")
        cmp.setup({
          snippet = { expand = function(args) luasnip.lsp_expand(args.body) end },
          mapping = cmp.mapping.preset.insert({
            ["<C-Space>"] = cmp.mapping.complete(),
            ["<CR>"] = cmp.mapping.confirm({ select = true }),
            ["<Tab>"] = cmp.mapping(function(fallback)
              if cmp.visible() then cmp.select_next_item()
              elseif luasnip.expand_or_jumpable() then luasnip.expand_or_jump()
              else fallback() end
            end, { "i", "s" }),
            ["<S-Tab>"] = cmp.mapping(function(fallback)
              if cmp.visible() then cmp.select_prev_item()
              elseif luasnip.jumpable(-1) then luasnip.jump(-1)
              else fallback() end
            end, { "i", "s" }),
          }),
          sources = cmp.config.sources({
            { name = "nvim_lsp" },
            { name = "luasnip" },
            { name = "buffer" },
            { name = "path" },
          }),
        })

        -- ==================== LSP SETUP ====================
        local capabilities = require("cmp_nvim_lsp").default_capabilities()

        vim.lsp.config("lua_ls", {
          capabilities = capabilities,
          filetypes = { "lua" },
          root_markers = { ".luarc.json", ".luacheckrc", ".stylua.toml", "stylua.toml", "selene.toml", ".git" },
          settings = {
            Lua = {
              diagnostics = { globals = { "vim" } },
              workspace = { library = vim.api.nvim_get_runtime_file("", true) },
            }
          }
        })

        vim.lsp.config("clangd", {
          capabilities = capabilities,
          cmd = { "clangd", "--background-index" },
          filetypes = { "c", "cpp", "objc", "objcpp", "cuda", "proto" },
          root_markers = { "compile_commands.json", "compile_flags.txt", ".git" },
        })

        vim.lsp.config("rust_analyzer", {
          capabilities = capabilities,
          filetypes = { "rust" },
          root_markers = { "Cargo.toml", "rust-project.json", ".git" },
          settings = {
            ["rust-analyzer"] = {
              cargo = { allFeatures = true },
              procMacro = { enable = true },
              diagnostics = { enable = true },
            }
          }
        })

        vim.lsp.config("jdtls", {
          capabilities = capabilities,
          filetypes = { "java", "javaproperties" },
          root_markers = { "pom.xml", "build.gradle", "build.gradle.kts", "settings.gradle", "settings.gradle.kts", ".git" },
          settings = {
            java = {
              configuration = { updateBuildConfiguration = "interactive" },
              diagnostics = { enable = true },
            }
          }
        })

        vim.lsp.config("pyright", {
          capabilities = capabilities,
          filetypes = { "python" },
          root_markers = { "pyproject.toml", "setup.py", "setup.cfg", "requirements.txt", "Pipfile", ".git" },
          settings = {
            python = {
              analysis = {
                typeCheckingMode = "basic",
                diagnosticMode = "workspace",
              }
            }
          }
        })

        vim.lsp.config("gopls", {
          capabilities = capabilities,
          filetypes = { "go", "gomod", "gowork", "gotmpl" },
          root_markers = { "go.work", "go.mod", ".git" },
          settings = {
            gopls = {
              analyses = { unusedparams = true },
              staticcheck = true,
            }
          }
        })

        vim.lsp.config("ts_ls", {
          capabilities = capabilities,
          filetypes = { "javascript", "javascriptreact", "typescript", "typescriptreact" },
          root_markers = { "package.json", "tsconfig.json", "jsconfig.json", ".git" },
          settings = {
            javascript = { format = { semicolons = "insert" } },
            typescript = { format = { semicolons = "insert" } },
          }
        })

        vim.lsp.config("nixd", {
          capabilities = capabilities,
          filetypes = { "nix" },
          root_markers = { "flake.nix", ".git" },
          settings = {
            nix = { enable = true },
          }
        })

        vim.lsp.config("texlab", {
          capabilities = capabilities,
          filetypes = { "tex", "plaintex", "bib" },
          root_markers = { ".latexmkrc", ".git" },
          settings = {
            texlab = {
              build = {
                executable = "latexmk",
                args = { "-pdf", "-interaction=nonstopmode", "%f" },
              },
              forwardSearch = {
                executable = "zathura",
                args = { "--synctex-forward", "%l:1:%f", "%p" },
              }
            }
          }
        })

        -- Enable LSP servers for configured filetypes
        vim.lsp.enable({ "lua_ls", "clangd", "rust_analyzer", "jdtls", "pyright", "gopls", "ts_ls", "nixd", "texlab" })

        -- ==================== DIAGNOSTICS ====================
        vim.diagnostic.config({ virtual_text = true, signs = true, update_in_insert = true, underline = true, severity_sort = true, float = { source = "always" } })
        vim.o.updatetime = 250
        vim.cmd [[autocmd CursorHold,CursorHoldI * lua vim.diagnostic.open_float(nil, {focus=false})]]

        -- ==================== DAP SETUP ====================
        local dap = require("dap")
        local dapui = require("dapui")
        dapui.setup({
          controls = {
            element = "repl",
            enabled = true,
            icons = {
              disconnect = "",
              pause = "",
              play = "",
              run_last = "",
              step_back = "",
              step_into = "",
              step_out = "",
              step_over = "",
              terminate = ""
            }
          },
        })
        
        -- Auto open/close DAP UI
        dap.listeners.after.event_initialized["dapui_config"] = function() dapui.open() end
        dap.listeners.before.event_terminated["dapui_config"] = function() dapui.close() end
        dap.listeners.before.event_exited["dapui_config"] = function() dapui.close() end

        -- ==================== C/C++/Rust DEBUGGING ====================
        -- Use lldb directly instead of lldb-dap which might not be available
        dap.adapters.lldb = {
          type = "executable",
          command = "lldb-dap", -- Will be available in PATH from lldb_18
          name = "lldb"
        }
        
        dap.configurations.cpp = {
          {
            name = "Launch C++ with LLDB",
            type = "lldb",
            request = "launch",
            program = function()
              return vim.fn.input("Path to executable: ", vim.fn.getcwd() .. "/", "file")
            end,
            cwd = vim.fn.getcwd(),
            stopOnEntry = false,
            args = {},
            runInTerminal = false,
            postRunCommands = {
              "process handle -p true -s false -n false SIGPIPE"
            }
          }
        }
        
        dap.configurations.c = dap.configurations.cpp
        
        dap.configurations.rust = {
          {
            name = "Launch Rust with LLDB",
            type = "lldb",
            request = "launch",
            program = function()
              local target_dir = vim.fn.getcwd() .. "/target/debug/"
              return vim.fn.input("Path to executable: ", target_dir, "file")
            end,
            cwd = vim.fn.getcwd(),
            stopOnEntry = false,
            args = {},
            runInTerminal = false,
          }
        }

        -- ==================== PYTHON DEBUGGING ====================
        dap.adapters.python = {
          type = "executable",
          command = "python", -- Will use the python from your system packages
          args = { "-m", "debugpy.adapter" }
        }
        
        dap.configurations.python = {
          {
            type = "python",
            request = "launch",
            name = "Launch Python file",
            program = function()
              return vim.fn.expand("%:p") -- Current file full path
            end,
            pythonPath = "python",
            console = "integratedTerminal",
          },
          {
            type = "python",
            request = "launch",
            name = "Launch Python file with args",
            program = function()
              return vim.fn.expand("%:p")
            end,
            args = function()
              local args_string = vim.fn.input("Arguments: ")
              return vim.split(args_string, " ", true)
            end,
            pythonPath = "python",
            console = "integratedTerminal",
          }
        }

        -- ==================== GO DEBUGGING ====================
        dap.adapters.delve = {
          type = "server",
          port = "38697",
          executable = {
            command = "dlv", -- Will be available from delve package in PATH
            args = { "dap", "-l", "127.0.0.1:38697" },
          }
        }
        
        dap.configurations.go = {
          {
            type = "delve",
            name = "Debug Go file",
            request = "launch",
            program = function()
              return vim.fn.expand("%:p") -- Current file full path
            end
          },
          {
            type = "delve",
            name = "Debug Go test",
            request = "launch",
            mode = "test",
            program = function()
              return vim.fn.getcwd() -- Current working directory
            end
          }
        }

        -- ==================== JAVA DEBUGGING ====================
        dap.configurations.java = {
          {
            type = "java",
            request = "attach",
            name = "Attach to JVM (port 5005)",
            hostName = "127.0.0.1",
            port = 5005
          }
        }

        -- ==================== KEYBINDINGS ====================
        -- Main debug controls
        vim.keymap.set("n", "<F5>", function()
          dap.continue()
        end, { desc = "Debug: Start/Continue" })
        
        vim.keymap.set("n", "<F6>", function()
          dap.terminate()
          dapui.close()
        end, { desc = "Debug: Stop and close UI" })
        
        vim.keymap.set("n", "<F10>", dap.step_over, { desc = "Debug: Step Over" })
        vim.keymap.set("n", "<F11>", dap.step_into, { desc = "Debug: Step Into" })
        vim.keymap.set("n", "<F12>", dap.step_out, { desc = "Debug: Step Out" })
        
        -- Breakpoint management
        vim.keymap.set("n", "<leader>b", dap.toggle_breakpoint, { desc = "Debug: Toggle Breakpoint" })
        vim.keymap.set("n", "<leader>B", function()
          dap.set_breakpoint(vim.fn.input("Breakpoint condition: "))
        end, { desc = "Debug: Set Conditional Breakpoint" })
        
        -- UI controls
        vim.keymap.set("n", "<leader>du", dapui.toggle, { desc = "Debug: Toggle UI" })
        vim.keymap.set("n", "<leader>dr", dap.repl.open, { desc = "Debug: Open REPL" })
        vim.keymap.set("n", "<leader>dl", dap.run_last, { desc = "Debug: Run Last" })
        
        -- Eval under cursor
        vim.keymap.set("n", "<leader>de", function()
          dapui.eval()
        end, { desc = "Debug: Evaluate expression" })
        vim.keymap.set("v", "<leader>de", function()
          dapui.eval()
        end, { desc = "Debug: Evaluate selection" })

        -- Debug signs
        vim.fn.sign_define("DapBreakpoint", { text = "🔴", texthl = "", linehl = "", numhl = "" })
        vim.fn.sign_define("DapBreakpointCondition", { text = "🟡", texthl = "", linehl = "", numhl = "" })
        vim.fn.sign_define("DapStopped", { text = "▶️", texthl = "", linehl = "debugPC", numhl = "" })

        -- ==================== HEADER FILETYPE DETECTION ====================
        -- Project-based detection for .h files (C vs C++)
        vim.filetype.add({
          extension = {
            h = function(path, bufnr)
              local dir = vim.fn.fnamemodify(path, ":h")
              
              -- Check for C++ project indicators in current and parent directories
              local function has_cpp_indicators(check_dir)
                -- Check for CMakeLists.txt
                if vim.fn.filereadable(check_dir .. "/CMakeLists.txt") == 1 then
                  local content = vim.fn.readfile(check_dir .. "/CMakeLists.txt")
                  for _, line in ipairs(content) do
                    if line:match("CXX") or line:match("cpp") or line:match("c++") then
                      return true
                    end
                  end
                end
                
                -- Check for .cpp files
                if vim.fn.glob(check_dir .. "/*.cpp") ~= "" then
                  return true
                end
                
                -- Check for .cc files
                if vim.fn.glob(check_dir .. "/*.cc") ~= "" then
                  return true
                end
                
                -- Check for Makefile with C++ indicators
                if vim.fn.filereadable(check_dir .. "/Makefile") == 1 then
                  local content = vim.fn.readfile(check_dir .. "/Makefile")
                  for _, line in ipairs(content) do
                    if line:match("g%+%+") or line:match("CXX") or line:match("%.cpp") then
                      return true
                    end
                  end
                end
                
                return false
              end
              
              -- Check current directory
              if has_cpp_indicators(dir) then
                return "cpp"
              end
              
              -- Check parent directory (for nested source structures)
              local parent = vim.fn.fnamemodify(dir, ":h")
              if parent ~= dir and has_cpp_indicators(parent) then
                return "cpp"
              end
              
              -- Default to C if no C++ indicators found
              return "c"
            end
          }
        })

        -- ==================== THEME & SETTINGS ====================
        vim.o.termguicolors = true
        vim.cmd([[colorscheme mirodark]])
        vim.cmd([[set clipboard+=unnamedplus]])
        vim.g.netrw_winsize = 25
        vim.g.netrw_liststyle = 3
        vim.opt.number = true
        vim.opt.cursorline = true
        vim.opt.tabstop = 2
        vim.opt.shiftwidth = 2
        vim.opt.expandtab = true
        vim.opt.softtabstop = 2
        
        -- Keybinding to manually toggle C/C++ if auto-detection is wrong
        vim.keymap.set("n", "<leader>tc", function()
          if vim.bo.filetype == "c" then
            vim.bo.filetype = "cpp"
            print("Switched to C++")
          else
            vim.bo.filetype = "c"
            print("Switched to C")
          end
        end, { desc = "Toggle C/C++ filetype" })
      '';
    };
  };
}
