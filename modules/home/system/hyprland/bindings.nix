{ pkgs, lib }:
let
  hlLib = import ./lib.nix { inherit lib; };

  mod = "SUPER";

  mkBind = keys: dispatcher: {
    _args = [
      keys
      dispatcher
    ];
  };
  mkBindOpts = keys: dispatcher: opts: {
    _args = [
      keys
      dispatcher
      opts
    ];
  };

  execBinds = [
    {
      key = "E";
      cmd = "${pkgs.thunar}/bin/thunar";
    }
    {
      key = "D";
      cmd = "discord";
    }
    {
      key = "B";
      cmd = "firefox";
    }
    {
      key = "SPACE";
      cmd = "qs ipc call launcher toggle";
    }
    {
      key = "RETURN";
      cmd = "kitty";
    }
  ];

  directions = [
    {
      key = "K";
      dir = "u";
    }
    {
      key = "J";
      dir = "d";
    }
    {
      key = "H";
      dir = "l";
    }
    {
      key = "L";
      dir = "r";
    }
  ];

  resizeBinds = [
    {
      key = "K";
      x = 0;
      y = -15;
    }
    {
      key = "J";
      x = 0;
      y = 15;
    }
    {
      key = "H";
      x = -15;
      y = 0;
    }
    {
      key = "L";
      x = 15;
      y = 0;
    }
  ];

  execEntries = map (b: mkBind "${mod} + ${b.key}" (hlLib.dsp.exec b.cmd)) execBinds;

  focusEntries = map (b: mkBind "${mod} + ${b.key}" (hlLib.dsp.focus b.dir)) directions;

  moveWindowEntries = map (
    b: mkBind "${mod} + SHIFT + ${b.key}" (hlLib.dsp.windowMoveDirection b.dir)
  ) directions;

  resizeEntries = map (
    b: mkBind "${mod} + ALT + ${b.key}" (hlLib.dsp.windowResizeRelative b.x b.y)
  ) resizeBinds;

  workspaceEntries = lib.flatten (
    map (
      i:
      let
        ws = i + 1;
        keys = "${mod} + code:1${toString i}";
        shiftKeys = "${mod} + SHIFT + code:1${toString i}";
      in
      [
        (mkBind keys (hlLib.dsp.focusWorkspace ws))
        (mkBind shiftKeys (hlLib.dsp.windowMoveWorkspace ws))
      ]
    ) (lib.range 0 8)
  );

  mouseEntries = [
    (mkBindOpts "${mod} + mouse:272" hlLib.dsp.windowDrag { mouse = true; })
    (mkBindOpts "${mod} + R" hlLib.dsp.windowResize { mouse = true; })
  ];
in
execEntries
++ [
  (mkBind "${mod} + Q" hlLib.dsp.windowClose)
  (mkBind "${mod} + F" (hlLib.dsp.windowFullscreen "maximized"))
  (mkBind "${mod} + SHIFT + F" (hlLib.dsp.windowFullscreen null))
  (mkBind "${mod} + D" (hlLib.dsp.exec "qs ipc call dash toggle"))
  (mkBind "${mod} + SHIFT + E" (hlLib.dsp.exec "qs ipc call logout toggle"))
  (mkBind "${mod} + CTRL + L" (hlLib.dsp.exec "qs ipc call lock lock"))
  (mkBind "XF86AudioRaiseVolume" (hlLib.dsp.exec "qs ipc call audio increment"))
  (mkBind "XF86AudioLowerVolume" (hlLib.dsp.exec "qs ipc call audio decrement"))
  (mkBind "XF86AudioMute" (hlLib.dsp.exec "qs ipc call audio mute"))
  (mkBind "XF86MonBrightnessUp" (hlLib.dsp.exec "qs ipc call brightness increment"))
  (mkBind "XF86MonBrightnessDown" (hlLib.dsp.exec "qs ipc call brightness decrement"))
]
++ focusEntries
++ moveWindowEntries
++ resizeEntries
++ workspaceEntries
++ mouseEntries
