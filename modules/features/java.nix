{
  category = "Programming languages";
  name = "java";

  homeManager = {
    pkgs,
    pkgs-unstable,
    ...
  }: {
    home.packages = [
      pkgs.jdk17
      pkgs-unstable.jdt-language-server
      pkgs-unstable.google-java-format
    ];

    opts.editor.lsp.servers.jdtls = {
      enable = true;
    };
  };
}
