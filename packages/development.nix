{ pkgs, lib, ... }: {
  nixpkgs.overlays = [
    (final: prev: {
      claude-code = prev.claude-code.override {
        manifest = lib.importJSON ./claude-code-manifest.json;
      };
    })
  ];

  virtualisation.docker = {
    enable = true;
  };

  environment.systemPackages = with pkgs; [
    # Nvim
    luarocks
    tree-sitter
    ast-grep
    prettier
    xmlformat

    # Languages
    gcc
    rustc
    rust-analyzer
    cargo
    mdbook
    python3
    javacc
    jdk21
    jdk25
    gradle
    maven
    dart
    nodejs

    # Tools
    claude-code
    lazygit
    postman
  ];

  environment.sessionVariables = {
    PATH = [ "$HOME/.cargo/bin" ];
  };
  environment.variables.EDITOR = "neovim";
}
