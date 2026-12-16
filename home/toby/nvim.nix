# Neovim and its tools. The config itself is a hand-cloned repo in ~/.config/nvim
{ pkgs, ... }:
let
  # Debug adapters under the executable names nvim-dap/rustaceanvim look for
  codelldb = pkgs.writeShellScriptBin "codelldb" ''
    exec ${pkgs.vscode-extensions.vadimcn.vscode-lldb}/share/vscode/extensions/vadimcn.vscode-lldb/adapter/codelldb "$@"
  '';
  debugpy-adapter = pkgs.writeShellScriptBin "debugpy-adapter" ''
    exec ${pkgs.python3.withPackages (ps: [ ps.debugpy ])}/bin/python -m debugpy.adapter "$@"
  '';
  js-debug-adapter = pkgs.writeShellScriptBin "js-debug-adapter" ''
    exec ${pkgs.vscode-js-debug}/bin/js-debug "$@"
  '';
in
{
  programs.neovim = {
    enable = true;
    defaultEditor = true;
    sideloadInitLua = true;

    # Tells the config to skip Mason and use the tools below
    extraWrapperArgs = [
      "--set"
      "NVIM_NO_MASON"
      "1"
    ];

    # On nvim's PATH only, after the user's PATH (so project dev shells win)
    extraPackages = with pkgs; [
      # C / C++ / CMake
      clang-tools
      neocmakelsp
      gersemi

      # Python
      pyright
      ty
      ruff
      black
      isort
      mypy
      python3Packages.flake8

      # JavaScript / TypeScript / web
      vtsls
      vscode-langservers-extracted # eslint, css, html, json
      oxlint
      prettierd
      emmet-language-server
      tailwindcss-language-server

      # Shell / data
      shellcheck
      shfmt
      bash-language-server
      jq

      # Others
      lua-language-server
      gopls

      # Debug adapters
      codelldb
      debugpy-adapter
      js-debug-adapter

      # nvim-treesitter (main) compiles parsers at runtime
      tree-sitter
      gcc
    ];
  };

  # Rust toolchains are managed by rustup
  home.packages = [ pkgs.rustup ];
}
