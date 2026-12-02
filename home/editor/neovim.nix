# Neovim via nixvim. lazy.nvim itself manages its own git-cloned plugins,
# which doesn't fit Nix, so this declares the same plugin set and keymaps
# LazyVim ships by default (telescope, treesitter, neo-tree, cmp, LSP, ...)
# through nixvim's modules instead of actually running LazyVim.
{ inputs, ... }:
{
  imports = [ inputs.nixvim.homeModules.nixvim ];

  programs.nixvim = {
    enable = true;
    # Build plugins with the system's nixpkgs (the flake input nixvim follows)
    # instead of a second nixpkgs instance of its own.
    nixpkgs.useGlobalPackages = true;
    viAlias = true;
    vimAlias = true;

    globals = {
      mapleader = " ";
      maplocalleader = "\\";
    };

    opts = {
      number = true;
      relativenumber = true;
      scrolloff = 4;
      signcolumn = "yes";
      wrap = false;
      ignorecase = true;
      smartcase = true;
      undofile = true;
      updatetime = 200;
      expandtab = true;
      shiftwidth = 2;
      tabstop = 2;
      termguicolors = true;
    };

    colorschemes.tokyonight = {
      enable = true;
      settings.style = "night";
    };

    plugins = {
      web-devicons.enable = true;
      lualine.enable = true;
      gitsigns.enable = true;
      comment.enable = true;
      indent-blankline.enable = true;
      which-key.enable = true;

      treesitter = {
        enable = true;
        highlight.enable = true;
        indent.enable = true;
      };

      telescope.enable = true;

      neo-tree = {
        enable = true;
        settings.filesystem.follow_current_file.enabled = true;
      };

      luasnip.enable = true;

      cmp = {
        enable = true;
        autoEnableSources = true;
        settings = {
          sources = [
            { name = "nvim_lsp"; }
            { name = "luasnip"; }
            { name = "path"; }
            { name = "buffer"; }
          ];
          mapping.__raw = ''
            cmp.mapping.preset.insert({
              ['<Tab>'] = cmp.mapping(cmp.mapping.select_next_item(), {'i', 's'}),
              ['<S-Tab>'] = cmp.mapping(cmp.mapping.select_prev_item(), {'i', 's'}),
              ['<CR>'] = cmp.mapping.confirm({ select = true }),
              ['<C-Space>'] = cmp.mapping.complete(),
            })
          '';
        };
      };

      # Same LSPs as home/editor/zed.nix, so diagnostics agree between editors.
      lsp = {
        enable = true;
        servers = {
          nixd.enable = true;
          basedpyright.enable = true;
          ruff.enable = true;
          rust_analyzer = {
            enable = true;
            # cargo and rustc are already on PATH from home/dev/rust.nix.
            installCargo = false;
            installRustc = false;
          };
          lua_ls.enable = true;
        };
        keymaps = {
          lspBuf = {
            K = "hover";
            gd = "definition";
            gD = "references";
            gi = "implementation";
            gt = "type_definition";
          };
          diagnostic = {
            "<leader>j" = "goto_next";
            "<leader>k" = "goto_prev";
          };
        };
      };

      conform-nvim = {
        enable = true;
        autoInstall.enable = true; # fetches nixfmt/ruff/rustfmt/stylua via Nix
        settings = {
          formatters_by_ft = {
            nix = [ "nixfmt" ];
            python = [ "ruff_format" ];
            rust = [ "rustfmt" ];
            lua = [ "stylua" ];
          };
          format_on_save = {
            lsp_format = "fallback";
            timeout_ms = 500;
          };
        };
      };

      mini = {
        enable = true;
        modules = {
          ai = { };
          pairs = { };
        };
      };
    };

    keymaps = [
      {
        mode = "n";
        key = "<leader>e";
        action = "<cmd>Neotree toggle<cr>";
        options.desc = "Toggle file explorer";
      }
      {
        mode = "n";
        key = "<leader>ff";
        action = "<cmd>Telescope find_files<cr>";
        options.desc = "Find files";
      }
      {
        mode = "n";
        key = "<leader>fg";
        action = "<cmd>Telescope live_grep<cr>";
        options.desc = "Live grep";
      }
      {
        mode = "n";
        key = "<leader>fb";
        action = "<cmd>Telescope buffers<cr>";
        options.desc = "Find buffers";
      }
      {
        mode = "n";
        key = "<leader>fh";
        action = "<cmd>Telescope help_tags<cr>";
        options.desc = "Help tags";
      }
    ];
  };

  home.sessionVariables.EDITOR = "nvim";
}
