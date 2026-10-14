{pkgs, ...}:
{

  # Backport of aquamarine v0.12.0; without it DisplayLink monitors only
  # attach when the compositor starts docked. Drop once nixpkgs has >= 0.12.
  nixpkgs.overlays = [
    (final: prev: {
      aquamarine = prev.aquamarine.overrideAttrs (old: {
        patches = (old.patches or [ ]) ++ [ ../patches/aquamarine-evdi-hotplug.patch ];
      });
    })
  ];

  # https://wiki.nixos.org/wiki/Hyprland
  programs.hyprland = {
    enable = true;
    withUWSM = true;
    xwayland.enable = true;
  };

  environment.systemPackages = with pkgs; [
    hyprlock
    hypridle
    hyprpaper
    waybar
    wofi
    rofi
    swaynotificationcenter
	  libnotify
    socat
    jq
    wl-clipboard
    brightnessctl
    playerctl
  ];

  xdg.portal = {
    enable = true;
    extraPortals = with pkgs; [ xdg-desktop-portal-hyprland ];
  };


  services.greetd = {
    enable = true;
    settings = rec {
      initial_session = {
        user = "tim";
        command = "start-hyprland";
      };
      default_session = initial_session;
    };
  };
}
