# Boot splash: the NixOS logo with a light chasing around the snowflake
# (plymouth-nixos-chase from github.com/DanielTallon/nix-packages).
{ inputs, pkgs, ... }:
let
  # The theme's own package definition, built with this flake's nixpkgs. The
  # frames are rendered at build time with these settings (a few seconds).
  # Every setting is listed in the nix-packages README.
  chase = pkgs.callPackage "${inputs.nix-packages}/plymouth-nixos-chase/package.nix" {
    settings = {
      # Logo height in pixels. 400 suits 1080p; 530 takes the same share of a
      # 1440p screen.
      height = 530;
      # Short glitch bursts once every 2 turns. Also set `theme` below to
      # "nixos-chase-glitch".
      # glitch = 2;
    };
  };
in
{
  boot.plymouth = {
    enable = true;
    theme = "nixos-chase";
    themePackages = [ chase ];
  };

  # Quiet boot, so kernel and udev messages don't cover the splash. The
  # Plymouth module adds `splash` itself. With `quiet`, systemd only prints
  # its status when a unit fails or stalls.
  boot.consoleLogLevel = 3; # the kernel still prints critical messages
  boot.kernelParams = [
    "quiet"
    "udev.log_level=3"
    "rd.udev.log_level=3"
    # The NVIDIA driver loads after the initrd, so without this Plymouth only
    # appears once it is up. With it, Plymouth starts right after Limine on
    # the firmware's framebuffer and moves to the NVIDIA driver when it loads.
    "plymouth.use-simpledrm"
  ];
}
