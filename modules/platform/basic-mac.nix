{  pkgs, username, homeDirectory, ... }:

{
  # Configuration for the home environment
  home = {
    # Username of the user
    username = "${username}";

    # Path to the user's home directory
    homeDirectory = "${homeDirectory}";

    # Paths to include in the session's PATH environment variable
    sessionPath = [
      "${homeDirectory}/.nix-profile/bin"
      "${homeDirectory}/bin"
      "${homeDirectory}/.local/bin"
    ];

    # State version for compatibility with Home Manager
    stateVersion = "26.05";

    # List of packages to install in the user's environment
    packages = with pkgs; [
      bat           # A cat clone with syntax highlighting
      bc            # An arbitrary precision calculator language
      btop          # A resource monitor
      dig           # DNS lookup utility
      fd            # A simple, fast and user-friendly alternative to find
      ffmpeg        # Audio/video conversion tool
      git           # Version control system
      gh            # GitHub CLI
      gnupg1        # GNU Privacy Guard (version 1)
      go            # Go programming language
      htop-vim      # Interactive process viewer with vim keybindings
      lazygit       # Simple terminal UI for git commands
      libjpeg       # JPEG image library
      ninja         # Build system
      nodejs_22     # Node.js runtime (version 22)
      nurl          # URL manipulation library
      pstree        # Display a tree of processes
      ripgrep       # A fast search tool
      rustup        # Rust toolchain installer
      tree          # Display directories as trees
      unzip         # Extract ZIP archives
      utm           # Virtual machine manager for macOS
      w3m           # Text-based web browser
      wget          # Command-line utility for downloading files
    ];

    # Configuration for user-specific files
    file = {
      # Input configuration for readline
      ".inputrc".text = ''
        set editing-mode vi
      '';

      # Configuration for PostgreSQL client
      ".psqlrc".text = ''
        \set QUIET 1
        \pset linestyle unicode
        \pset border 2
        \set COMP_KEYWORD_CASE upper
        \set PSQL_EDITOR "/usr/bin/vim"
        \pset pager off
        \timing
        \pset format wrapped
        \pset null '<null>'
      '';

      # Configuration for ghostty terminal emulator
      # ghostty.nix can't be used for Mac :(
      ".config/ghostty/config".text = ''
      window-padding-color = background
      theme = Dark Pastel
      custom-shader = "shaders/cursor_blaze.glsl"
      #custom-shader = "shaders/inside-the-matrix.glsl"
      background-opacity = 0.75
      macos-titlebar-style = hidden
      cursor-color = #ff0000
      cursor-style-blink = true
      adjust-cursor-height = 30%
      font-family = "Iosevka Nerd Font Propo"
      font-style = Light
      font-size = 18
      keybind = global:shift+cmd+space=toggle_quick_terminal
      keybind = shift+ctrl+r=reload_config
      '';
    };

    # Environment variables for the session
    sessionVariables = {
      EDITOR = "nvim";                            # Set Neovim as the default editor
      TERM = "xterm-256color";                    # Set terminal type for color support
      PG_PASS = "${homeDirectory}/.pgpass";       # Path to PostgreSQL password file
    };
  };

  # Configuration for additional programs
  programs = {
    home-manager.enable = true;  # Enable Home Manager

    # Configuration for eza, a modern ls replacement
    eza = {
      enable = true;
      enableZshIntegration = true;
      git = true;                # Enable git integration
      icons = "auto";            # Automatically enable icons
    };

    # Configuration for fzf, a fuzzy finder
    fzf = {
      enable = true;
      enableZshIntegration = true;
    };

    # Configuration for oh-my-posh, a prompt theme engine
    oh-my-posh = {
      enable = true;
      enableZshIntegration = true;
      useTheme = "the-unnamed";  # Set the theme to "the-unnamed"
    };
  };

  targets = {
    darwin = {
      # Copies real .app bundles (not symlinks into /nix/store) into
      # ~/Applications/Home Manager Apps so Spotlight/Launch Services can
      # find them — /nix is mounted `nobrowse` on macOS, so anything only
      # reachable via a symlink into the store is otherwise invisible to
      # Spotlight. First activation after enabling this prompts for macOS's
      # "App Management" permission for whatever runs `home-manager switch`.
      copyApps.enable = true;
    };
  };
}
