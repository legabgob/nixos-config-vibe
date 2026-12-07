# System-wide modules shared by every host.
{
  imports = [
    ./core
    ./hardware/nvidia.nix
    ./hardware/mouse.nix
    ./kernel
    ./desktop
    ./gaming
    ./dev.nix
  ];
}
