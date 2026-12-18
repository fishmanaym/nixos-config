{...}: {
  flake.nixosModules.shells = {
    config,
    lib,
    ...
  }: let
    shellAliases = {
      wifi = "nmcli device wifi";
      # suspend = "systemctl suspend";
      rebuild = "sudo nixos-rebuild switch --flake $XDG_CONFIG_HOME/nixos#$HOSTNAME";
    };

    interactiveShellInit = ''
      nr() {
        if [ $# -eq 0 ]; then
          echo "Usage: nr <program> [args...]" >&2
          return 1
        fi
        local pkg="$1"
        shift
        nix run "nixpkgs#$pkg" -- "$@"
      }
    '';

    # login to mango on tty1
    loginShellInit = ''
      if uwsm check may-start; then
          exec uwsm start default
      fi
    '';

    cfg = config.programs;
  in {
    programs.bash = {
      enable = true;
      inherit shellAliases loginShellInit interactiveShellInit;
    };

    # move bash history to .cache to keep home clean
    environment.sessionVariables.HISTFILE = lib.mkIf cfg.bash.enable "$XDG_CACHE_HOME/bash/history";
    system.userActivationScripts.bashHistoryFoldersCreate = lib.mkIf cfg.bash.enable "mkdir -p $XDG_CACHE_HOME/bash";

    programs.zsh = {
      enable = false;
      inherit shellAliases loginShellInit interactiveShellInit;
      syntaxHighlighting.enable = true;
      histFile = "$XDG_CACHE_HOME/zsh/history";
    };
    environment.shells = lib.mkIf cfg.zsh.enable [cfg.zsh.package];
  };
}
