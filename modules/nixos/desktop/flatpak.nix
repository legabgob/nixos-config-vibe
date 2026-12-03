# Flatpak apps, declared here and installed system-wide from Flathub by
# nix-flatpak (github.com/gmodena/nix-flatpak). A systemd service installs
# what is listed at each rebuild; removing an app from the list uninstalls it.
# Apps installed by hand with `flatpak install` are left alone.
{ inputs, ... }:
{
  imports = [ inputs.nix-flatpak.nixosModules.nix-flatpak ];

  services.flatpak = {
    enable = true;
    # Flathub is nix-flatpak's default remote.
    packages = [
      # Cider 4, the Apple Music client (Cider Collective's own Flathub
      # package). Needs a Cider licence from taproom.cider.sh and an Apple
      # Music subscription; you sign in inside the app.
      "sh.cider.Cider"
    ];
    # Flatpak apps update on their own, not with the flake inputs.
    update.auto = {
      enable = true;
      onCalendar = "weekly";
    };
  };
}
