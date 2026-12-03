{ pkgs, ... }:

{
  home.username = "thesystemsdev";
  home.homeDirectory = "/home/thesystemsdev";

  home.stateVersion = "26.11";

  programs.home-manager.enable = true;

  # User-level polkit authentication agent.
  services.hyprpolkitagent.enable = true;

  # User development tools.
  home.packages = with pkgs; [
    go
    python3
  ];

  # Cargo-installed command-line tools.
  home.sessionPath = [
    "$HOME/.cargo/bin"
  ];

  programs.git = {
    enable = true;

    settings = {
      init.defaultBranch = "main";

      core.editor = "nvim";

      pull.rebase = true;
      push.autoSetupRemote = true;
      fetch.prune = true;

      rerere.enabled = true;

      diff.colorMoved = "default";
    };

    aliases = {
      gs = "status";
    };
  };

  # Declaratively deploy Hyprland Lua configuration.
  xdg.configFile."hypr" = {
    source = ./hyprland;
    recursive = true;
  };
  
  xdg.configFile."ghostty/config".source = ./ghostty/config;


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


  xdg.configFile."quickshell" = {
    source = ./quickshell;
    recursive = true;
  };
}