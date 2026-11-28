{ pkgs, ... }: {
  environment.systemPackages = with pkgs; [
    noisetorch
    pavucontrol
    pulseaudio # pactl; talks to pipewire-pulse, does not start PulseAudio
  ];

  security.rtkit.enable = true;
  services.pulseaudio.enable = false;

  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    # JACK via PipeWire makes 32-bit Steam/SDL SIGSEGV and wedges Discord's Pulse client.
    jack.enable = false;
    wireplumber = {
      enable = true;
      extraConfig = {
        "10-disable-camera" = {
          "wireplumber.profiles" = { main."monitor.libcamera" = "disabled"; };
        };
      };
    };
  };
}
