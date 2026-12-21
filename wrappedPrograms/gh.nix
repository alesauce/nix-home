{inputs, ...}: let
  ghModule = {
    config,
    lib,
    pkgs,
    ...
  }: {
    options.settings = lib.mkOption {
      type = lib.types.attrsOf lib.types.anything;
      default = {};
      description = "gh CLI config.yml settings.";
    };

    config = {
      package = lib.mkDefault pkgs.gh;
      constructFiles.configYml = {
        content = builtins.toJSON config.settings;
        relPath = "config.yml";
      };
      runShell = [
        ''
          ghConfigDir="''${XDG_CONFIG_HOME:-$HOME/.config}/gh"
          mkdir -p "$ghConfigDir"
          cp -f ${lib.escapeShellArg config.constructFiles.configYml.path} "$ghConfigDir/config.yml"
        ''
      ];
    };
  };
in {
  flake.modules.programs.gh = ghModule;

  perSystem = {pkgs, ...}: {
    packages.gh = inputs.wrapper-modules.lib.wrapPackage {
      inherit pkgs;
      imports = [ghModule];
      settings.git_protocol = "ssh";
    };
  };
}
