{inputs, ...}: {
  category = "Tools";
  name = "k8";

  homeManager = {
    pkgs-unstable,
    inputs,
    system,
    ...
  }: {
    home.packages = with pkgs-unstable; [
      kubectl
      kubelogin-oidc
      kind
      kustomize
      inputs.sofka.packages.${system}.sofka
    ];
  };
}
