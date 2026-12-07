{inputs, ...}: [
  (import ./golangci-lint.nix)
  (import ./tinycast.nix)
  inputs.claude-code.overlays.default
]
