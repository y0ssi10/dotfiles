{
  description = "y0ssi10's Nix configuration";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs?ref=nixpkgs-unstable";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-darwin = {
      url = "github:LnL7/nix-darwin";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    treefmt-nix = {
      url = "github:numtide/treefmt-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    neorex.url = "github:alexrlocke/neorex";
    agent-skills = {
      url = "github:Kyure-A/agent-skills-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    janestreet-agent-skills = {
      url = "github:janestreet/agent_skills";
      flake = false;
    };
    yomiyasu = {
      url = "github:nanaism/yomiyasu";
      flake = false;
    };
    mattpocock-skills = {
      url = "github:mattpocock/skills";
      flake = false;
    };
  };

  outputs =
    inputs@{
      self,
      nixpkgs,
      home-manager,
      nix-darwin,
      treefmt-nix,
      neorex,
      agent-skills,
      ...
    }:
    let
      system = "aarch64-darwin";
      pkgs = import nixpkgs {
        inherit system;
        config.allowUnfree = true;
      };
      mkHomeConfig =
        username:
        import ./nix/home-manager {
          inherit
            inputs
            system
            home-manager
            agent-skills
            neorex
            pkgs
            username
            ;
        };
      mkDarwinConfig =
        username:
        import ./nix/nix-darwin {
          inherit system nix-darwin username;
        };
      treefmtEval = treefmt-nix.lib.evalModule pkgs {
        projectRootFile = "flake.nix";
        programs = {
          nixfmt.enable = true;
        };
      };
    in
    {
      apps = (
        import ./nix/apps {
          inherit nixpkgs;
        }
      );

      darwinConfigurations = (mkDarwinConfig "y0ssi10") // {
        runner = (mkDarwinConfig "runner").default;
      };

      homeConfigurations = (mkHomeConfig "y0ssi10") // {
        runner = (mkHomeConfig "runner").default;
      };

      formatter.${system} = treefmtEval.config.build.wrapper;

      checks.${system}.formatting = treefmtEval.config.build.check self;
    };
}
