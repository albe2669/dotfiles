{
  description = "A NixOS configuration made by a silly goose way over their head";

  nixConfig = {
    experimental-features = [
      "nix-command"
      "flakes"
    ];
  };

  # These urls should coincide with the stateVersion variable in the variables.nix file
  inputs = {
    flake-parts.url = "github:hercules-ci/flake-parts";
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.05"; # Use stable for now
    nixpkgs-unstable.url = "github:nixos/nixpkgs/nixos-unstable";

    home-manager = {
      url = "github:nix-community/home-manager/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixos-generators = {
      url = "github:nix-community/nixos-generators";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixos-wsl = {
      url = "github:nix-community/NixOS-WSL/main";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };

    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-darwin = {
      url = "github:LnL7/nix-darwin/nix-darwin-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixos-hardware = {
      url = "github:NixOS/nixos-hardware/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixgl = {
      url = "github:nix-community/nixGL";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };

    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
      # Do NOT make home-manager follow ours until ours has the `storeId` option.
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };

    firefox-addons = {
      url = "gitlab:rycee/nur-expressions?dir=pkgs/firefox-addons";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    hyprland = {
      url = "github:hyprwm/hyprland";
      # inputs.nixpkgs.follows = "nixpkgs-unstable"; # Commented so it uses the cache
    };

    hyprland-plugins = {
      url = "github:hyprwm/hyprland-plugins";
      inputs.hyprland.follows = "hyprland";
    };

    stylix = {
      url = "github:nix-community/stylix/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-jetbrains-plugins = {
      url = "github:nix-community/nix-jetbrains-plugins";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };

    spicetify-nix = {
      url = "github:Gerg-L/spicetify-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    elephant = {
      url = "github:abenz1267/elephant";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    walker = {
      url = "github:abenz1267/walker";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
      inputs.elephant.follows = "elephant";
    };

    mac-app-util = {
      url = "github:hraban/mac-app-util";
      # NOTE: do NOT make nixpkgs follow ours. mac-app-util builds itself via
      # cl-nix-lite, and its Common Lisp deps break everything
    };

    git-widget = {
      url = "github:albe2669/git-widget";
      # url = "path:../git-widget";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };

    ccusage = {
      url = "github:ryoppippi/ccusage";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };

    claude-code = {
      url = "github:sadjow/claude-code-nix";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };

    llm-agents = {
      url = "github:numtide/llm-agents.nix";
      inputs = {
        nixpkgs.follows = "nixpkgs-unstable";
        flake-parts.follows = "flake-parts";
      };
    };

    kiln = {
      # Local clone; switch to `github:albe2669/kiln` once `main` is pushed.
      url = "git+file:/Users/arn/Documents/Coding/Rust/kiln?shallow=1";
    };
    git-hooks = {
      url = "github:cachix/git-hooks.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    preflight = {
      url = "git+https://github.com/albe2669/preflight?rev=b8afe5b1b46008d29ec51f869bcc3ded79f153b1";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    sofka = {
      url = "github:nklmilojevic/sofka";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    kotlin-nvim = {
      # Editor-side client for JetBrains kotlin-lsp; not in nixpkgs,
      # upstream ships no flake.nix
      url = "github:AlexandrosAlexiou/kotlin.nvim";
      flake = false;
    };

    nixvim = {
      url = "github:nix-community/nixvim";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };

    omniwm = {
      # `programs.omniwm` HM module, package overlay, settings helpers
      url = "github:mst-mkt/omniwm.nix";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };

    kache = {
      url = "github:kunobi-ninja/kache/stable";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };
  };

  outputs = inputs @ {flake-parts, ...}:
    flake-parts.lib.mkFlake {inherit inputs;} {
      debug = false;
      imports = [
        inputs.git-hooks.flakeModule

        ./variables.nix
        ./theme.nix

        ./modules

        ./hosts
      ];

      systems = [
        "x86_64-linux"
        "aarch64-darwin"
        "x86_64-darwin"
      ];

      perSystem = {
        config,
        pkgs,
        system,
        ...
      }: {
        _module.args.pkgs = import inputs.nixpkgs-unstable {
          inherit system;

          # Necessary for installing paid or non-free software
          config.allowUnfree = true;
        };

        formatter = pkgs.alejandra;
        packages = import ./pkgs {inherit pkgs;};
        pre-commit.settings.hooks = {
          alejandra = {
            enable = true;
          };
          statix = {
            enable = true;
            settings.config = toString ./statix.toml;
          };
          gen-host-readmes = {
            enable = true;
            entry = "${./scripts/gen-host-readmes.sh}";
            pass_filenames = false;
          };
        };

        devShells.default = pkgs.mkShellNoCC {
          packages = config.pre-commit.settings.enabledPackages;
          shellHook = config.pre-commit.shellHook;
        };
      };
    };
}
