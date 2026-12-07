# Raw HID access to the mouse for configuration tools that talk to it
# directly, such as OpenMouse over WebHID in Helium. Without this, Chromium
# sees the mouse but cannot open /dev/hidraw*, which only root can read.
#
# Only the mouse's vendor gets access, not every hidraw device: the keyboard
# is one too, and open access to it would let any program read keystrokes.
# `uaccess` gives the user logged in at the screen read and write while they
# are logged in, the same way NixOS handles game controllers.
{ pkgs, ... }:
let
  # USB vendor IDs, from HID_ID in /sys/class/hidraw/hidraw*/device/uevent.
  vendors = {
    # SteelSeries: the Aerox 5 Wireless (1038:1852 through its dongle). The
    # whole vendor, so the mouse also works over its USB-C cable, which shows
    # up with a different product ID.
    "1038" = "SteelSeries";
  };

  rules = pkgs.writeTextFile {
    name = "mouse-hidraw-udev-rules";
    # The number matters: uaccess is applied in 73-seat-late.rules, so the tag
    # has to be set by an earlier file. services.udev.extraRules lands in
    # 99-local.rules, too late for it.
    destination = "/etc/udev/rules.d/70-mouse-hidraw.rules";
    text = pkgs.lib.concatStrings (
      pkgs.lib.mapAttrsToList (id: brand: ''
        # ${brand}
        KERNEL=="hidraw*", SUBSYSTEM=="hidraw", ATTRS{idVendor}=="${id}", TAG+="uaccess"
      '') vendors
    );
  };
in
{
  services.udev.packages = [ rules ];
}
