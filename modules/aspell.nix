_: {
  flake.modules.nixos.base = {pkgs, ...}: {
    environment.systemPackages = with pkgs; [
      aspellDicts.en
      aspellDicts.es
    ];

    environment.etc."aspell.conf".text = ''
      master en_US
      add-extra-dicts es.rws
    '';
  };
}
