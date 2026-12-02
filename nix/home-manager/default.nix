{
  inputs,
  system,
  username,
  home-manager,
  agent-skills,
  neorex,
  pkgs,
}:
let
  homeDirectory =
    if pkgs.stdenv.hostPlatform.isDarwin then
      "/Users/${username}"
    else
      throw "Unsupported system: ${system}";
in
{
  default = home-manager.lib.homeManagerConfiguration {
    inherit pkgs;
    extraSpecialArgs = {
      inherit inputs;
    };
    modules = [
      agent-skills.homeManagerModules.default
      {
        home = {
          inherit username;
          homeDirectory = homeDirectory;
          stateVersion = "25.11";
        };
        programs.home-manager.enable = true;
      }
      {
        programs.agent-skills = {
          enable = true;
          sources = {
            janestreet = {
              input = "janestreet-agent-skills";
            };
            yomiyasu = {
              input = "yomiyasu";
              subdir = "skills";
            };
            mattpocock-productivity = {
              input = "mattpocock-skills";
              subdir = "skills/productivity";
            };
          };
          skills = {
            enableAll = [
              "janestreet"
              "yomiyasu"
            ];
            enable = [
              "grill-me"
              "grilling"
            ];
          };
          targets.agents.enable = true;
        };
      }
      {
        home.packages = with pkgs; [
          bash
          bat
          coreutils
          curl
          delta
          diffutils
          direnv
          docker
          eza
          fastfetch
          fd
          findutils
          fzf
          gawk
          gettext
          gh
          ghq
          git
          gnused
          gnupg
          gnugrep
          herdr
          jq
          k9s
          kubectl
          kind
          lazydocker
          lazygit
          mise
          navi
          neorex.packages.${system}.default
          neovim
          nkf
          nix-zsh-completions
          ripgrep
          sheldon
          shellcheck
          starship
          tree-sitter
          vim
          yq
        ];
      }
      {
        home.file.".zshenv".text = ''
          # Set ZDOTDIR before loading the actual .zshenv
          export XDG_CONFIG_HOME="${homeDirectory}/.config"
          export ZDOTDIR="$XDG_CONFIG_HOME/zsh"

          # Source the actual .zshenv from ZDOTDIR
          if [[ -f "$ZDOTDIR/.zshenv" ]]; then
            source "$ZDOTDIR/.zshenv"
          fi
        '';
      }
      (
        { config, lib, ... }:
        let
          dotfilesDir = "${homeDirectory}/workspace/github.com/y0ssi10/dotfiles";
          outOfStore = path: config.lib.file.mkOutOfStoreSymlink "${dotfilesDir}/${path}";
        in
        {
          xdg = {
            enable = true;
            configHome = "${homeDirectory}/.config";
            cacheHome = "${homeDirectory}/.cache";
            dataHome = "${homeDirectory}/.local/share";
            stateHome = "${homeDirectory}/.local/state";
            configFile = {
              "alacritty/alacritty.toml".source = outOfStore ".config/alacritty/alacritty.toml";
              "bat/config".source = ./../../.config/bat/config;
              "direnv/direnv.toml".source = ./../../.config/direnv/direnv.toml;
              "gh/config.yml".source = outOfStore ".config/gh/config.yml";
              "git/config".source = ./../../.config/git/config;
              "git/ignore".source = ./../../.config/git/ignore;
              "herdr/config.toml".source = outOfStore ".config/herdr/config.toml";
              "lazygit/config.yml".source = outOfStore ".config/lazygit/config.yml";
              "mise/config.toml".source = outOfStore ".config/mise/config.toml";
              "navi/config.yaml".source = outOfStore ".config/navi/config.yaml";
              "navi/snippets".source = outOfStore ".config/navi/snippets";
              "npm/npmrc".source = ./../../.config/npm/npmrc;
              "nvim".source = outOfStore ".config/nvim";
              "python/startup.py".source = ./../../.config/python/startup.py;
              "rex/init.lua".source = outOfStore ".config/rex/init.lua";
              "rex/plugins".source = outOfStore ".config/rex/plugins";
              "ripgrep/config".source = outOfStore ".config/ripgrep/config";
              "scripts".source = outOfStore ".config/scripts";
              "starship/starship.toml".source = outOfStore ".config/starship/starship.toml";
              "zeno".source = outOfStore ".config/zeno";
              "zsh/.zshrc".source = outOfStore ".config/zsh/.zshrc";
              "zsh/.zshenv".source = outOfStore ".config/zsh/.zshenv";
              "zsh/.zprofile".source = outOfStore ".config/zsh/.zprofile";
              "zsh/lazy.zsh".source = outOfStore ".config/zsh/lazy.zsh";
              "zsh/plugins.toml".source = outOfStore ".config/zsh/plugins.toml";
            };
            dataFile = {
              "gnupg/gpg-agent.conf".source = ./../../.config/gnupg/gpg-agent.conf;
            };
          };
          home.activation.gnupgPermissions = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
            mkdir -p "${homeDirectory}/.local/share/gnupg"
            chmod 700 "${homeDirectory}/.local/share/gnupg"
          '';
        }
      )
    ];
  };
}
