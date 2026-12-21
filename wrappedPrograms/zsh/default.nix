{inputs, ...}: let
  zshModule = {
    pkgs,
    lib,
    ...
  }: let
    # Strip .sh suffix so zsh autoload resolves function names from fpath.
    functionsDir = pkgs.runCommand "zsh-site-functions" {} ''
      mkdir -p $out
      for f in ${./functions}/*.sh; do
        ln -s "$f" "$out/$(basename "$f" .sh)"
      done
    '';
  in {
    config = {
      env = {
        EDITOR = "nvim";
        VISUAL = "nvim";
      };

      runtimePkgs = with pkgs; [
        bat
        bat-extras.batman
        eza
        fd
        fzf
        zoxide
      ];

      zshAliases = {
        cat = "bat";
        ls = "eza --icons --classify --binary --header --long";
        man = "batman";
        ssh = "TERM=xterm-256color ssh";

        ",g" = "git";
        ",ga" = "git add";
        ",gaa" = "git add -A";
        ",gb" = "git branch";
        ",gch" = "git checkout";
        ",gcl" = "git clone";
        ",gco" = "git commit";
        ",gcom" = "git commit --message";
        ",gcoa" = "git commit --amend";
        ",gcoan" = "git commit --amend --no-edit";
        ",gdf" = "git diff";
        ",gdfs" = "git diff --staged";
        ",gl" = "git log --decorate --pretty=format:'%C(auto)%h %C(green)(%as)%C(reset)%C(blue) %<(20,trunc) %an%C(reset) %s%C(auto)%d'";
        ",gm" = "git merge";
        ",gma" = "git merge --abort";
        ",gmc" = "git merge --continue";
        ",gms" = "git merge --squash";
        ",gpl" = "git pull --rebase";
        ",gps" = "git push";
        ",grs" = "git restore";
        ",grss" = "git restore --staged";
        ",gs" = "git status";
        ",gsw" = "git switch";
        ",grb" = "git rebase";
        ",grba" = "git rebase --abort";
        ",grbc" = "git rebase --continue";

        ",tk" = "tmux kill-session";
        ",tka" = "tmux kill-server";
        ",tkt" = "tmux kill-session -t";
        ",tls" = "tmux ls";
        ",tn" = "tmux new";
        ",ta" = "tmux attach -t";
      };

      zshenv.content = ''
        export LESSHISTFILE="''${XDG_DATA_HOME:-$HOME/.local/share}/less_history"
        export CARGO_HOME="''${XDG_CACHE_HOME:-$HOME/.cache}/cargo"
        export RPROMPT=""
      '';

      zshrc.content = ''
        HISTFILE="''${XDG_DATA_HOME:-$HOME/.local/share}/zsh/history"
        HISTSIZE=10000
        SAVEHIST=10000
        setopt EXTENDED_HISTORY
        setopt HIST_EXPIRE_DUPS_FIRST
        setopt HIST_IGNORE_DUPS
        setopt HIST_IGNORE_SPACE
        setopt SHARE_HISTORY
        setopt AUTO_CD

        autoload -Uz compinit && compinit

        if [[ $options[zle] = on ]]; then
          zvm_after_init_commands+=(eval "$(${lib.getExe pkgs.atuin} init zsh)")
        fi

        source ${pkgs.zsh-vi-mode}/share/zsh-vi-mode/zsh-vi-mode.plugin.zsh
        source ${pkgs.zsh-fast-syntax-highlighting}/share/zsh/plugins/fast-syntax-highlighting/fast-syntax-highlighting.plugin.zsh
        source ${pkgs.zsh-autosuggestions}/share/zsh-autosuggestions/zsh-autosuggestions.zsh
        source ${pkgs.zsh-autopair.src}/zsh-autopair.plugin.zsh

        eval "$(${pkgs.zoxide}/bin/zoxide init zsh)"
        eval "$(${lib.getExe pkgs.starship} init zsh)"
        eval "$(${lib.getExe pkgs.mise} activate zsh)"
        eval "$(${lib.getExe pkgs.direnv} hook zsh)"

        fpath=(${functionsDir} $fpath)
        autoload -Uz -- ${functionsDir}/*(N:t)
      '';
    };
  };
in {
  flake.modules.programs.zsh = zshModule;

  perSystem = {pkgs, ...}: {
    packages.zsh = inputs.wrapper-modules.wrappers.zsh.wrap {
      inherit pkgs;
      imports = [zshModule];
    };
  };
}
