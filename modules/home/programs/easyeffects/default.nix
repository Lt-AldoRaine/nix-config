{ ... }:
let
  band = { frequency, type, gain ? 0.0, q ? 0.7, mode ? "RLC (BT)", slope ? "x1" }: {
    inherit frequency type gain q mode slope;
    mute = false;
    solo = false;
    width = 4.0;
  };

  vocalEq = {
    band0 = band {
      frequency = 80.0;
      type = "Hi-pass";
      mode = "RLC (BT)";
      slope = "x2";
    };
    band1 = band {
      frequency = 220.0;
      type = "Bell";
      gain = -2.5;
      q = 0.8;
      mode = "RLC (MT)";
    };
    band2 = band {
      frequency = 400.0;
      type = "Bell";
      gain = -2.0;
      q = 1.1;
      mode = "BWC (MT)";
      slope = "x2";
    };
    band3 = band {
      frequency = 3500.0;
      type = "Bell";
      gain = 1.5;
      q = 0.9;
      mode = "BWC (BT)";
      slope = "x2";
    };
    band4 = band {
      frequency = 10000.0;
      type = "Hi-shelf";
      gain = 1.0;
      mode = "LRX (MT)";
    };
  };
in {
  services.easyeffects = {
    enable = true;
    preset = "vocaster";

    extraPresets.vocaster.input = {
      blocklist = [ ];
      plugins_order = [
        "filter#0"
        "equalizer#0"
        "compressor#0"
        "deesser#0"
        "limiter#0"
      ];

      "filter#0" = {
        balance = 0.0;
        bypass = false;
        equal-mode = "IIR";
        frequency = 80.0;
        gain = 0.0;
        input-gain = -12.0;
        mode = "RLC (BT)";
        output-gain = 0.0;
        quality = 0.707;
        slope = "x2";
        type = "High-pass";
        width = 4.0;
      };

      "equalizer#0" = {
        balance = 0.0;
        bypass = false;
        input-gain = 0.0;
        left = vocalEq;
        right = vocalEq;
        mode = "IIR";
        num-bands = 5;
        output-gain = 0.0;
        pitch-left = 0.0;
        pitch-right = 0.0;
        split-channels = false;
      };

      "compressor#0" = {
        attack = 12.0;
        boost-amount = 0.0;
        boost-threshold = -72.0;
        bypass = false;
        dry = -80.01;
        hpf-frequency = 10.0;
        hpf-mode = "Off";
        input-gain = 0.0;
        input-to-link = 0.0;
        input-to-sidechain = 0.0;
        knee = -6.0;
        link-to-input = 0.0;
        link-to-sidechain = 0.0;
        lpf-frequency = 20000.0;
        lpf-mode = "Off";
        makeup = 0.0;
        mode = "Downward";
        output-gain = 0.0;
        ratio = 3.0;
        release = 180.0;
        release-threshold = -40.0;
        sidechain = {
          lookahead = 0.0;
          mode = "RMS";
          preamp = 0.0;
          reactivity = 10.0;
          source = "Middle";
          stereo-split-source = "Left/Right";
          type = "Feed-forward";
        };
        sidechain-to-input = 0.0;
        sidechain-to-link = 0.0;
        stereo-split = false;
        threshold = -18.0;
        wet = 0.0;
      };

      "deesser#0" = {
        bypass = false;
        detection = "RMS";
        f1-freq = 4000.0;
        f1-level = -6.0;
        f2-freq = 8000.0;
        f2-level = -6.0;
        f2-q = 1.5;
        input-gain = 0.0;
        laxity = 15;
        makeup = 0.0;
        mode = "Split";
        output-gain = 0.0;
        ratio = 3.0;
        sc-listen = false;
        threshold = -22.0;
      };

      "limiter#0" = {
        alr = false;
        alr-attack = 5.0;
        alr-knee = 0.0;
        alr-release = 50.0;
        attack = 2.0;
        bypass = false;
        dithering = "None";
        gain-boost = false;
        input-gain = 0.0;
        input-to-link = 0.0;
        input-to-sidechain = 0.0;
        link-to-input = 0.0;
        link-to-sidechain = 0.0;
        lookahead = 5.0;
        mode = "Herm Wide";
        output-gain = 0.0;
        oversampling = "None";
        release = 8.0;
        sidechain-preamp = 0.0;
        sidechain-to-input = 0.0;
        sidechain-to-link = 0.0;
        sidechain-type = "Internal";
        stereo-link = 100.0;
        threshold = -2.0;
      };
    };
  };
}
