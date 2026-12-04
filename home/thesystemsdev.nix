{ pkgs, ... }:

let
  # Dedicated Python environment for the BlueZ D-Bus pairing agent.
  bluetoothPython = pkgs.python3.withPackages (ps: with ps; [
    dbus-python
    pygobject3
  ]);

  # Launch the Bluetooth agent with its required Python dependencies.
  bluetoothAgent = pkgs.writeShellScriptBin "bt-agent" ''
    exec ${bluetoothPython}/bin/python3 "$@"
  '';

in
{
  home.username = "thesystemsdev";
  home.homeDirectory = "/home/thesystemsdev";

  home.stateVersion = "26.11";

  programs.home-manager.enable = true;

  # User-level polkit authentication agent.
  services.hyprpolkitagent.enable = true;

gtk = {
  enable = true;
  colorScheme = "dark";
};

dconf = {
  enable = true;
  settings."org/gnome/desktop/interface".color-scheme = "prefer-dark";
};

  # User packages.
  home.packages = with pkgs; [
    go
    python3
    bluetoothAgent
  ];

  # Cargo-installed command-line tools.
  home.sessionPath = [
    "$HOME/.cargo/bin"
  ];

  # Git configuration.
  programs.git = {
    enable = true;

    includes = [
      { path = "~/.config/git/local"; }
    ];

    settings = {
      init.defaultBranch = "main";

      core.editor = "nvim";

      pull.rebase = true;
      push.autoSetupRemote = true;
      fetch.prune = true;

      rerere.enabled = true;

      diff.colorMoved = "default";
    };
  };

  # Declaratively deploy Hyprland Lua configuration.
  xdg.configFile."hypr" = {
    source = ./hyprland;
    recursive = true;
  };

  # Quickshell and its user systemd service.
programs.quickshell = {
  enable = true;
  systemd = {
    enable = true;
    target = "graphical-session.target";
  };
};
  # Ghostty configuration.
  xdg.configFile."ghostty/config".source = ./ghostty/config;

  # Zsh configuration.
  programs.zsh = {
    enable = true;
    enableCompletion = true;

    # autosuggestion.enable = true;
    # syntaxHighlighting.enable = true;

    history = {
      size = 10000;
      save = 10000;
      share = true;
      ignoreDups = true;
      ignoreSpace = true;
    };

    shellAliases = {
      ll = "ls -lah";
      la = "ls -A";
      cls = "clear";
      c = "clear";
    };
  };

  # Quickshell configuration.
  xdg.configFile."quickshell" = {
    source = ./quickshell;
    recursive = true;
  };

  # User scripts, including Bluetooth and screenshot helpers.
  home.file.".local/scripts" = {
    source = ./scripts;
    recursive = true;
  };

  xdg.configFile."mpv" = {
     source = ./mpv;
     recursive = true;
  };
}
