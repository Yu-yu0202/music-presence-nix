flake:
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.services.music-presence;
in
{
  options.services.music-presence = {
    enable = lib.mkEnableOption "Music Presence";

    package = lib.mkOption {
      type = lib.types.package;
      default = flake.packages.${pkgs.stdenv.hostPlatform.system}.default;
      defaultText = lib.literalExpression "inputs.music-presence.packages.\${pkgs.stdenv.hostPlatform.system}.default";
      description = "The Music Presence package to install and run.";
    };

    systemdTarget = lib.mkOption {
      type = lib.types.str;
      default = "graphical-session.target";
      description = "The user systemd target that starts and stops Music Presence.";
    };
  };

  config = lib.mkIf cfg.enable {
    home.packages = [ cfg.package ];

    systemd.user.services.music-presence = {
      Unit = {
        Description = "Music Presence";
        After = [ cfg.systemdTarget ];
        PartOf = [ cfg.systemdTarget ];
      };

      Service = {
        ExecStart = lib.getExe cfg.package;
        Restart = "on-failure";
        RestartSec = 5;
      };

      Install.WantedBy = [ cfg.systemdTarget ];
    };
  };
}
