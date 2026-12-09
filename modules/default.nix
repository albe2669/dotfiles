{
  lib,
  config,
  inputs,
  ...
}: let
  autoImport = import ../lib/auto-import.nix lib;
  helpers = import ../lib/helpers.nix;

  featureFiles = autoImport ../modules/features;
  rawFeatures = map import featureFiles;

  resolve = value:
    if builtins.isFunction value
    then
      resolve (value {
        inherit config inputs;
      })
    else if builtins.isList value
    then value
    else [value];

  features = builtins.concatLists (map resolve rawFeatures);

  byKey = key:
    builtins.foldl' (
      acc: f:
        if f ? ${key}
        then acc // {${f.name} = f.${key};}
        else acc
    ) {}
    recordedFeatures;
  featureNixos = byKey "nixos";
  featureDarwin = byKey "darwin";
  featureHomeManager = byKey "homeManager";

  # Extracts package derivations from a module body's package lists,
  # unwrapping mkIf/mkMerge/mkOverride. Values that cannot be forced
  # (config-dependent conditions at module-call time) are skipped; the
  # static `software` list covers those features.
  collectPackages = value: let
    step = v:
      if builtins.isList v
      then builtins.concatLists (map collectPackages v)
      else if v ? _type && v._type == "if"
      then
        (
          let
            c = builtins.tryEval v.condition;
          in
            if c.success && c.value
            then collectPackages v.content
            else []
        )
      else if v ? _type && v._type == "merge"
      then builtins.concatLists (map collectPackages v.contents)
      else if v ? _type && (v._type == "override" || v._type == "order")
      then collectPackages v.content
      else [v];
    r = builtins.tryEval (step value);
  in
    if r.success
    then r.value
    else [];

  # Wraps a feature module so its body records every package it installs
  # into opts.software, mapped to the feature's category. Nothing is
  # forced unless opts.software is read (host README generation only).
  wrapModule = category: mod:
    if builtins.isFunction mod
    then lib.setFunctionArgs (args: wrapModule category (mod args)) (lib.functionArgs mod)
    else let
      extraction = builtins.tryEval (
        map (p: p.pname or p.name) (
          collectPackages (mod.home.packages or mod.environment.systemPackages or [])
        )
      );
      recorded =
        if extraction.success
        then
          builtins.listToAttrs (
            map (n: {
              name = n;
              value = [category];
            })
            extraction.value
          )
        else {};
      withSoftware = body:
        body
        // {
          opts =
            (body.opts or {})
            // {
              software = recorded;
            };
        };
    in
      if mod ? config || mod ? options
      then
        mod
        // {
          config = withSoftware (mod.config or {});
        }
      else withSoftware mod;

  recordedFeatures =
    map (
      f:
        if f ? showInReadme && !f.showInReadme
        then f
        else
          f
          // (lib.optionalAttrs (f ? nixos) {nixos = wrapModule f.category f.nixos;})
          // (lib.optionalAttrs (f ? darwin) {darwin = wrapModule f.category f.darwin;})
          // (lib.optionalAttrs (f ? homeManager) {homeManager = wrapModule f.category f.homeManager;})
    )
    features;

  autoCombined =
    builtins.foldl' (
      acc: f: let
        auto = {system, ...}: let
          isDarwin = helpers.isDarwin system;
          osMod =
            if isDarwin
            then f.darwin or null
            else f.nixos or null;
          hmMod = f.homeManager or null;
        in {
          imports = lib.optional (osMod != null) osMod;
          hm.imports = lib.optional (hmMod != null) hmMod;
        };
      in
        acc
        // {
          ${f.name} =
            if f ? combined
            then
              args: let
                autoResult = auto args;
                combinedResult = f.combined args;
              in
                {
                  imports = (autoResult.imports or []) ++ (combinedResult.imports or []);
                  hm.imports = (autoResult.hm.imports or []) ++ (combinedResult.hm.imports or []);
                }
                // (lib.removeAttrs combinedResult [
                  "imports"
                  "hm"
                ])
                // (lib.removeAttrs autoResult [
                  "imports"
                  "hm"
                ])
            else auto;
        }
    ) {}
    recordedFeatures;

  # Static escape hatch for packages a feature installs indirectly and
  # cannot be auto-recorded. If software is omitted, the feature name
  # itself maps to the category. showInReadme = false excludes the
  # feature entirely from the category mapping.
  software =
    builtins.foldl' (
      acc: f:
        if f ? showInReadme && !f.showInReadme
        then acc
        else let
          pkgs = f.software or [f.name];
        in
          builtins.foldl' (
            s: pkg:
              if builtins.elem f.category categories
              then s // {${pkg} = f.category;}
              else builtins.throw "feature ${f.name}: category \"${f.category}\" not in categories list"
          )
          acc
          pkgs
    ) {}
    recordedFeatures;

  categories = [
    "Tools"
    "Software"
    "System software"
    "Programming languages"
    "Programming tools"
  ];
in {
  options.flake.modules = lib.mkOption {
    type = lib.types.attrsOf (lib.types.attrsOf lib.types.deferredModule);
    default = {};
    description = "Dendritic modules organized by class (nixos, homeManager, darwin, combined)";
  };

  options.flake.software = lib.mkOption {
    type = lib.types.attrsOf lib.types.str;
    default = {};
    description = "Package name to category mapping, derived from feature metadata";
  };

  config.flake.modules.nixos = featureNixos;
  config.flake.modules.darwin = featureDarwin;
  config.flake.modules.homeManager = featureHomeManager;
  config.flake.modules.combined = autoCombined;
  config.flake.software = software;
  options.flake.categories = lib.mkOption {
    type = lib.types.listOf lib.types.str;
    default = [];
    description = "Canonical category buckets for host README generation";
  };
  config.flake.categories = categories;

  imports =
    [
      ./home-manager-wiring.nix
      ./home-standalone.nix
    ]
    ++ (autoImport ./configurations);
}
