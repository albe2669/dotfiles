{pkgs, ...}: {
  kotlin-lsp = pkgs.callPackage ./kotlin-lsp {};
  ccstatusline = pkgs.callPackage ./ccstatusline {};
}
