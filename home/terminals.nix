{ pkgs, ... }:
{
  # Kitty and ghostty configs are kept verbatim (kitty has kittens/scripts next to it)
  xdg.configFile."kitty".source = ./files/kitty;
  xdg.configFile."ghostty/config.ghostty".source = ./files/ghostty/config.ghostty;

  # tmux plugins come from nixpkgs instead of a tpm git clone
  programs.tmux = {
    enable = true;
    prefix = "C-x";
    mouse = true;
    baseIndex = 1;
    plugins = with pkgs.tmuxPlugins; [
      sensible
      {
        plugin = yank;
        extraConfig = ''
          set -g @yank_selection 'clipboard'
          set -g @yank_selection_mouse 'clipboard'
        '';
      }
    ];
    extraConfig = ''
      set-option -sa terminal-overrides ",xterm*:Tc"

      # Open panes in same workdir using -/+
      bind c new-window -c "#{pane_current_path}"
      bind + split-window -h -c "#{pane_current_path}"
      bind - split-window -v -c "#{pane_current_path}"
      unbind '"'
      unbind %

      # Switch panes using Alt-arrow without prefix
      bind -n M-Left select-pane -L
      bind -n M-Right select-pane -R
      bind -n M-Up select-pane -U
      bind -n M-Down select-pane -D

      set-option -g renumber-windows on
    '';
  };
}
