{ pkgs, ... }: {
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
