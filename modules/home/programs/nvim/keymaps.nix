{ config, lib, ... }: {
  programs.nixvim = {
    globals = {
      mapleader = " ";
      mapLocalleader = " ";
    };

    plugins.which-key = {
      enable = true;
      settings = {
        delay = 600;
        icons = {
          breadcrumb = "»";
          group = "+";
          separator = ""; # ➜
          mappings = false;
        };

      };
    };

    keymaps =
      let
        normal =
          lib.mapAttrsToList
            (key: action: {
              mode = "n";
              inherit action key;
            })
            {
              "<Space>" = "<NOP>";

              # "k" = "v:count == 0 ? 'gk' : 'k'";
              # "j" = "v:count == 0 ? 'gj' : 'j'";

              # "<leader>a" = "function() require'harpoon':list():add() end";
              # "<C-e>" = "function() require'harpoon'.ui:toggle_quick_menu(require'harpoon':list()) end";
              # "<C-j>" = "function() require'harpoon':list():select(1) end";
              # "<C-k>" = "function() require'harpoon':list():select(2) end";
              # "<C-l>" = "function() require'harpoon':list():select(3) end";
              # "<C-m>" = "function() require'harpoon':list():select(4) end";
              # "<C-S-P>" = "fucntion() require'harpoon':list()prev() end";
              # "<C-S-N>" = "fucntion() require'harpoon':list()next() end";

              "<C-d>" = "<C-d>zz";
              "<C-u>" = "<C-u>zz";
              "U" = "vim.cmd.redo";
              "n" = "nzzzv";
              "N" = "Nzzzv";
              "<leader>tt" = "<Cmd>Neotree toggle<CR>";
              "<leader>tf" = "<Cmd>Neotree focus<CR>";
            };
        visual =
          lib.mapAttrsToList
            (key: action: {
              mode = "v";
              inherit action key;
            })
            {
              "J" = ":m '>+1<CR>gv=gv";
              "K" = ":m '<-2<CR>gv=gv";
            };
      in
      config.lib.nixvim.keymaps.mkKeymaps { options.silent = true; } (normal ++ visual);

  };
}
