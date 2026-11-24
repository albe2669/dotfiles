_: {
  category = "Programming tools";
  name = "programming-tools";
  software = [
    "just"
    "lefthook"
    "openssl"
    "pkg-config"
    "opentofu"
    "devenv"
  ];

  homeManager = {
    pkgs,
    pkgs-unstable,
    ...
  }: {
    home.packages = with pkgs; [
      just
      lefthook
      openssl
      pkg-config
      pkgs-unstable.devenv
    ];

    opts = {
      editor = {
        lsp.servers = {
          bashls.enable = true;
          tofu_ls.enable = true;
        };
      };

      tsGrammars = with pkgs-unstable.vimPlugins.nvim-treesitter.builtGrammars; [
        tree-sitter-bash
        tree-sitter-hcl
      ];
    };
  };
}
