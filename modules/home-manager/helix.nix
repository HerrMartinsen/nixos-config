{ pkgs, lib, ... }:

{
  programs.helix = {
    extraPackages = with pkgs; [
      pyright
      ruff
      nixfmt
      nixd
      ltex-ls-plus
      texlab
      lua-language-server
      tree-sitter
    ];
    enable = true;
    defaultEditor = true;
    settings = {
      theme = "catppuccin_mocha";
      editor = {
        default-yank-register = "+";
        cursor-shape.insert = "bar";
        auto-save.after-delay = {
          timeout = 3000;
          enable = true;
        };

        line-number = "relative";
        indent-guides = {
          skip-levels = 1;
          render = true;
        };

        gutters = [
          "diff"
          "diagnostics"
          "line-numbers"
          "spacer"
        ];
        bufferline = "multiple";
        word-completion.trigger-length = 3;
      };
    };

    languages = {
      language = [
        {
          name = "nix";
          language-servers = [
            "nixd"
          ];
          auto-format = true;
          formatter.command = lib.getExe pkgs.nixfmt;
        }
        {
          name = "cpp";
          auto-format = true;
        }
        {
          name = "python";
          auto-format = true;
          language-servers = [
            "pyright"
            "ruff"
          ];
          formatter = {
            command = "ruff";
            args = [
              "format"
              "-"
            ];
          };
        }
        {
          name = "latex";
          language-servers = [
            "texlab"
            "ltex-ls-plus"
          ];
        }
      ];
      language-server = {
        nixd.command = "nixd";
        pyright = {
          command = "pyright-langserver";
          args = [ "--stdio" ];
        };

        ruff = {
          command = "ruff";
          args = [ "server" ];
        };
        ltex-ls-plus = {
          command = "ltex-ls-plus";
          config.language = "de-DE";
        };
      };
    };
  };
}
