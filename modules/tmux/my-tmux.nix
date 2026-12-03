{ pkgs, ... }:
let
  my-tmux-config = pkgs.fetchFromGitHub {
    owner = "runih";
    repo = "my-tmux-config";
    rev = "f712acbc5287800e62b6907f049054372cc47f8e";
    hash = "sha256-eGUaDvAUZrN8sm9+384+Wpdjfa5WhUwDEM2y5a6ZaMA=";
  };
  my-tmux-config-with-titles = pkgs.runCommand "my-tmux-config-with-titles" {} ''
    mkdir -p $out
    cp -r ${my-tmux-config}/. $out/
    chmod -R u+w $out/
    cat > $out/rename-window.sh << 'EOF'
#!/bin/bash
read -p "Window Name: " WINDOW_NAME
if [[ -n "$WINDOW_NAME" ]]; then
  tmux rename-window "$WINDOW_NAME"
fi
EOF
    chmod +x $out/rename-window.sh

    cat > $out/rename-session.sh << 'EOF'
#!/bin/bash
read -p "Session Name: " SESSION_NAME
if [[ -n "$SESSION_NAME" ]]; then
  tmux rename-session "$SESSION_NAME"
fi
EOF
    chmod +x $out/rename-session.sh

    cat >> $out/tmux.conf << 'EOF'

# Popup-style window/session rename, matching the bind-key N new-session popup.
if-shell '[ $(echo "$(tmux -V | sed "s/^tmux \([0-9.]*\).*/\1/") >= 3.2" | bc) -eq 1 ]' \
  'bind-key R { display-popup -h 3 -E "~/.config/tmux/rename-window.sh" }'
if-shell '[ $(echo "$(tmux -V | sed "s/^tmux \([0-9.]*\).*/\1/") >= 3.2" | bc) -eq 1 ]' \
  'bind-key S { display-popup -h 3 -E "~/.config/tmux/rename-session.sh" }'

# Terminal window title and tmux window name: relay whatever title the
# running program sets (e.g. Claude Code's animated status), falling back
# to the current process when nothing has set one. pane_title defaults to
# the hostname until a program sets it via an OSC title escape sequence,
# so compare against that to detect the "untouched" case.
set-option -g set-titles on
set-option -g set-titles-string "#{session_name}: #{?#{==:#{pane_title},#{host_short}},#{pane_current_command},#{pane_title}}"
set-option -g automatic-rename on
set-option -g automatic-rename-format "#{?#{==:#{pane_title},#{host_short}},#{pane_current_command},#{pane_title}}"

# Claude Code / TUI optimizations
set -sg escape-time 0
set -g history-limit 50000
set -g focus-events on
set -g allow-passthrough on

# Remove home-manager's session-vars guard from the tmux environment so that
# new panes always source hm-session-vars.sh and pick up sessionVariables.
set-environment -gu __HM_SESS_VARS_SOURCED
EOF
  '';
  tpm = pkgs.fetchFromGitHub {
    owner = "tmux-plugins";
    repo = "tpm";
    rev = "99469c4a9b1ccf77fade25842dc7bafbc8ce9946";
    hash = "sha256-hW8mfwB8F9ZkTQ72WQp/1fy8KL1IIYMZBtZYIwZdMQc=";
  };
in
  {
  home = {
    packages = with pkgs; [
      bc
    ];
    file."bin/tmux-session-name" = {
      text = ''
        #!/usr/bin/env bash
        tmux display-message -p '#S'
      '';
      executable = true;
    };
    file."bin/tmux-window-name" = {
      text = ''
        #!/usr/bin/env bash
        tmux display-message -p '#W'
      '';
      executable = true;
    };
  };
  programs.tmux = {
    enable = true;
  };

  xdg.configFile.tmux = {
    source = my-tmux-config-with-titles;
    recursive = true;
  };
  xdg.configFile."tmux/plugins/tpm" = {
    source = tpm;
    recursive = true;
  };
}
