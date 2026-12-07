# Everyday desktop apps referenced by the niri keybinds.
{ inputs, pkgs, ... }:
let
  # Discord 1.0.170 and later only load the modules nixpkgs ships when
  # resources/build_info.json sets disableUpdater and localModulesRoot.
  # Without them Discord stops at start with "Cannot find module
  # 'discord_desktop_core'". nixpkgs fixed this in NixOS/nixpkgs#596428; until
  # that reaches nixos-unstable, this adds the two keys itself. It leaves the
  # file alone once nixpkgs sets them, so it can stay, but it can also go then.
  discord = pkgs.discord.override {
    unwrappedDiscord = pkgs.discord.passthru.unwrappedDiscord.overrideAttrs (old: {
      nativeBuildInputs = (old.nativeBuildInputs or [ ]) ++ [ pkgs.jq ];
      postInstall = (old.postInstall or "") + ''
        for app in "$out"/opt/*/; do
          info="''${app}resources/build_info.json"
          [ -f "$info" ] || continue
          jq --arg root "''${app}modules" \
            'if has("localModulesRoot") then . else . + { disableUpdater: true, localModulesRoot: $root } end' \
            "$info" > build_info.json
          install -m444 build_info.json "$info"
        done
      '';
    });
  };
in
{
  imports = [
    ./kitty.nix
    inputs.zen-browser.homeModules.beta
    inputs.helium.homeModules.default
  ];

  # Zen (Firefox-based). Binary and app-id: zen-beta.
  programs.zen-browser = {
    enable = true;
    setAsDefaultBrowser = true;
    policies = {
      DisableAppUpdate = true; # Nix updates it
      DisableTelemetry = true;
      DisableFirefoxStudies = true;
      DisablePocket = true;
      DontCheckDefaultBrowser = true;
    };
  };
  xdg.mimeApps.enable = true; # needed for setAsDefaultBrowser to take effect

  # Helium, a Chromium-based browser (helium.computer), for sites that want
  # Chromium. Packaged from the official .deb by a community flake that
  # follows Helium's releases; it runs natively on Wayland here because
  # NIXOS_OZONE_WL is set. Zen stays the default browser.
  programs.helium.enable = true;

  home.packages = with pkgs; [
    nautilus
    loupe # images
    papers # PDFs
    mpv
    file-roller
    pavucontrol
    discord
  ];

  # Dark GTK/Qt apps to match Noctalia's dark theme.
  dconf.settings."org/gnome/desktop/interface".color-scheme = "prefer-dark";
  gtk = {
    enable = true;
    theme = {
      name = "adw-gtk3-dark";
      package = pkgs.adw-gtk3;
    };
    iconTheme = {
      name = "Papirus-Dark";
      package = pkgs.papirus-icon-theme;
    };
  };

  home.pointerCursor = {
    enable = true;
    name = "Adwaita";
    package = pkgs.adwaita-icon-theme;
    size = 24;
    gtk.enable = true;
  };

  xdg.userDirs = {
    enable = true;
    createDirectories = true;
  };
}
