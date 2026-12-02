# Login screen. Noctalia Greeter (from nixpkgs) runs on greetd inside its own
# small wlroots compositor, so it shows on both monitors with the portrait one
# upright. niri is the default session; the picker lists every installed
# Wayland session (Plasma too, when my.desktop.plasma is on).
#
# Wallpaper and colours: Noctalia's Settings > Security > Noctalia Greeter >
# Sync Now (or Auto-Sync) copies them over, without a password prompt for
# vars.username.
#
# If the greeter ever fails to start, Ctrl+Alt+F2 gives a text login. Set
# useNoctaliaGreeter = false to go back to tuigreet.
{
  config,
  lib,
  pkgs,
  vars,
  ...
}:
let
  useNoctaliaGreeter = true;

  inherit (vars.monitors) main side;
in
if useNoctaliaGreeter then
  {
    services.displayManager.noctalia-greeter = {
      enable = true;
      passwordlessSyncUsers = [ vars.username ];
      cursorTheme = {
        package = pkgs.adwaita-icon-theme;
        name = "Adwaita";
      };
      settings = {
        session.default = "Niri"; # the Name= of niri's session file
        user.default = vars.username; # opens straight on the password field
        keyboard = {
          inherit (vars.keyboard) layout;
          numlock = true;
        }
        // lib.optionalAttrs (vars.keyboard.variant != "") { inherit (vars.keyboard) variant; };
        cursor.size = 24;
        # Same arrangement as niri (home/desktop/niri/config.kdl): the portrait
        # LCD on the left, rotated like niri's `transform "270"`, the OLED to
        # its right and vertically centred.
        output = {
          layout = "${side}:0,0; ${main}:1440,560";
          scales = "${side}:1; ${main}:1";
          transforms = "${side}:270";
        };
      };
    };

    # Hand the greeter the installed session files directly, as the upstream
    # NixOS module does, instead of relying on the PAM environment.
    services.greetd.settings.default_session.command = lib.concatStringsSep " " [
      (lib.getExe' pkgs.coreutils "env")
      "XDG_DATA_DIRS=${config.services.displayManager.sessionData.desktops}/share"
      (lib.getExe' config.services.displayManager.noctalia-greeter.package "noctalia-greeter-session")
    ];
  }
else
  {
    services.greetd = {
      enable = true;
      useTextGreeter = true;
      settings.default_session = {
        command = lib.concatStringsSep " " [
          (lib.getExe pkgs.tuigreet)
          "--time"
          "--asterisks"
          "--remember"
          "--remember-session"
          "--sessions ${config.services.displayManager.sessionData.desktops}/share/wayland-sessions"
          "--cmd ${lib.getExe' config.programs.niri.package "niri-session"}"
        ];
        user = "greeter";
      };
    };
  }
