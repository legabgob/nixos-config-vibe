{ config, lib, ... }:
{
  # Limine, like CachyOS. Every NixOS generation is a boot entry, which is the
  # NixOS equivalent of CachyOS's "boot into a snapper snapshot".
  # Switching bootloader later is just a rebuild; it only needs the ESP on /boot.
  boot.loader = {
    limine = {
      enable = true;
      maxGenerations = 10; # keeps the ESP from filling up
      # Secure Boot via sbctl, once keys are enrolled:
      # secureBoot.enable = true;

      # Noctalia's default wallpaper and palette, so the menu matches the
      # desktop. Any image works as the wallpaper (PNG, JPEG, BMP, QOI); it is
      # copied to the ESP, so keep it to a few MB.
      style = {
        wallpapers = [ "${config.programs.noctalia.package}/share/noctalia/assets/noctalia-wallpaper.png" ];
        interface = {
          resolution = "2560x1440"; # Limine falls back to another mode if the firmware lacks it
          branding = "NixOS";
          brandingColor = "fff59b"; # Noctalia primary
          helpHidden = true; # the keybinds line at the top
        };
        graphicalTerminal = {
          font.scale = "2x2";
          # Noctalia's terminal colours: black, red, green, yellow, blue,
          # magenta, cyan, white, then their bright versions.
          palette = "11112d;fd4663;9bfece;fff59b;a9aefe;fd4663;9bfece;f3edf7";
          brightPalette = "21215f;fd4663;9bfece;fff59b;a9aefe;fd4663;9bfece;ffffff";
          foreground = "f3edf7";
          brightForeground = "ffffff";
          # Panel behind the menu: Noctalia's surface colour, half see-through
          # (the first two digits are the transparency).
          background = "80070722";
          margin = 96;
          marginGradient = 8;
        };
      };
    };
    efi.canTouchEfiVariables = true;
    timeout = 3;
  };

  boot.tmp.cleanOnBoot = true;

  hardware.enableRedistributableFirmware = lib.mkDefault true;
}
