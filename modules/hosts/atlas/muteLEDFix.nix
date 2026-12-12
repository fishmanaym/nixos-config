{...}: {
  flake.nixosModules.muteLEDFix = {pkgs, ...}: let
    switchLight = pkgs.writeShellScript "switchLight.sh" ''
      case "$(${pkgs.util-linux}/bin/runuser -u 1000 -- env XDG_RUNTIME_DIR=/run/user/1000 ${pkgs.wireplumber}/bin/wpctl get-volume @DEFAULT_AUDIO_SINK@ 2>/dev/null)" in
        *"[MUTED]"*)
          ${pkgs.alsa-tools}/bin/hda-verb /dev/snd/hwC1D0 0x20 0x500 0x0B && ${pkgs.alsa-tools}/bin/hda-verb /dev/snd/hwC1D0 0x20 0x400 0x7778
          ;;
        *)
          ${pkgs.alsa-tools}/bin/hda-verb /dev/snd/hwC1D0 0x20 0x500 0x0B && ${pkgs.alsa-tools}/bin/hda-verb /dev/snd/hwC1D0 0x20 0x400 0x7774
          ;;
      esac
    '';

    muteled = pkgs.writeShellScript "muteled.sh" ''
      case "$2" in
        MUTE) ${switchLight} ;;
      esac
    '';
  in {
    services.acpid = {
      enable = true;
      handlers = {
        muteledfix = {
          event = "button/mute.*";
          action = "${muteled} $1";
        };
      };
    };
  };
}
