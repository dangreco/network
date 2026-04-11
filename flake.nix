{
  description = "dangreco/network environment";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-parts.url = "github:hercules-ci/flake-parts";
    git-hooks = {
      url = "github:cachix/git-hooks.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    inputs@{ flake-parts, ... }:
    flake-parts.lib.mkFlake { inherit inputs; } {
      imports = [ inputs.git-hooks.flakeModule ];
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "aarch64-darwin"
        "x86_64-darwin"
      ];
      perSystem =
        {
          config,
          pkgs,
          ...
        }:
        {
          pre-commit.settings.hooks = {
            nixfmt.enable = true;
            yamlfmt.enable = true;
            yamllint.enable = true;
            terraform-format.enable = true;
            terraform-validate.enable = true;
            tflint.enable = true;

            encrypt = {
              enable = true;
              name = "Encrypt secrets with sops and age";
              entry = "task sops:encrypt";
              pass_filenames = false;
            };
          };

          devShells = {
            default =
              let
                __zed = pkgs.writers.writeJSON "settings.json" {
                  languages.OpenTofu = {
                    language_servers = [ "tofu-ls" ];
                    formatter.external = {
                      command = "${pkgs.opentofu}/bin/tofu";
                      arguments = [
                        "fmt"
                        "-"
                      ];
                    };
                  };
                  lsp.tofu-ls.binary = {
                    path = "${pkgs.tofu-ls}/bin/tofu-ls";
                    arguments = [ "serve" ];
                  };
                };
              in
              pkgs.mkShell {
                packages =
                  with pkgs;
                  [
                    nil
                    nixd
                    nixfmt
                    go-task
                    opentofu
                    tofu-ls
                    tflint
                    sops
                    age
                  ]
                  ++ config.pre-commit.settings.enabledPackages;

                shellHook = ''
                  mkdir -p .zed
                  ln -sf ${__zed} .zed/settings.json
                  ${config.pre-commit.shellHook}
                '';
              };

            ci = pkgs.mkShell {
              packages =
                with pkgs;
                [
                  go-task
                  opentofu
                  tflint
                  sops
                  age
                ]
                ++ config.pre-commit.settings.enabledPackages;

              shellHook = ''
                ${config.pre-commit.shellHook}
              '';
            };
          };
        };
    };
}
