{ ... }: {
  imports = [ ./hardware-configuration.nix ];

  services.openssh.enable = true;

  home-manager.sharedModules = [
    {
      xdg.terminal-exec.settings.default = [ "com.mitchellh.ghostty.desktop" ];
    }
  ];

  hardware.nvidia = {
    open = true;
  };

  services.xserver.videoDrivers = [ "nvidia" ];

  system.stateVersion = "26.05";
}
