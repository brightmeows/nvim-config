-- Rust：rustaceanvim 接管 rust-analyzer，crates.nvim 补 Cargo.toml。
-- 行为源：LazyVim extras/lang/rust.lua；LazyVim.* 调用改走本配置口径。
return {
  {
    "mrcjkb/rustaceanvim",
    ft = { "rust" },
    opts = {
      server = {
        on_attach = function(_, bufnr)
          vim.keymap.set("n", "<leader>cR", function()
            vim.cmd.RustLsp("codeAction")
          end, { desc = "Rust Code Action", buffer = bufnr })
          vim.keymap.set("n", "<leader>dr", function()
            vim.cmd.RustLsp("debuggables")
          end, { desc = "Rust Debuggables", buffer = bufnr })
        end,
        default_settings = {
          ["rust-analyzer"] = {
            cargo = {
              allFeatures = true,
              loadOutDirsFromCheck = true,
              buildScripts = { enable = true },
            },
            checkOnSave = true,
            diagnostics = { enable = true },
            procMacro = { enable = true },
            files = {
              exclude = {
                ".direnv",
                ".git",
                ".jj",
                ".github",
                ".gitlab",
                "bin",
                "node_modules",
                "target",
                "venv",
                ".venv",
              },
              watcher = "client",
            },
          },
        },
      },
    },
    config = function(_, opts)
      opts.dap = {
        adapter = function()
          if vim.fn.has("win32") == 1 then
            return false
          end
          local codelldb = require("meow").mason_bin("codelldb")
          if not codelldb then
            return false
          end
          local ext = vim.fn.has("mac") == 1 and ".dylib" or ".so"
          local lib = vim.fn.expand("$MASON/opt/lldb/lib/liblldb" .. ext)
          return require("rustaceanvim.config").get_codelldb_adapter(codelldb, lib)
        end,
      }
      vim.g.rustaceanvim = vim.tbl_deep_extend("keep", vim.g.rustaceanvim or {}, opts or {})
      if vim.fn.executable("rust-analyzer") == 0 then
        Snacks.notify.warn("rust-analyzer 不在 PATH，请先安装 https://rust-analyzer.github.io/", {
          title = "rustaceanvim",
        })
      end
    end,
  },
  {
    "Saecki/crates.nvim",
    event = { "BufRead Cargo.toml" },
    opts = {
      completion = { crates = { enabled = true } },
      lsp = {
        enabled = true,
        actions = true,
        completion = true,
        hover = true,
      },
    },
  },
}
