{
  category = "Programming languages";
  name = "odin";
  software = [
    "odin"
    "ols"
  ];

  homeManager = {pkgs-unstable, ...}: {
    home.packages = with pkgs-unstable; [
      odin
      ols
    ];

    opts.editor.lsp.servers.ols = {
      enable = true;
      # ols locates the core library by building the file under the cursor
      # against the default ODIN_ROOT; the wrapper from nixpkgs sets it.
    };

    opts.tsGrammars = [
      pkgs-unstable.vimPlugins.nvim-treesitter.builtGrammars.tree-sitter-odin
    ];
  };
}
