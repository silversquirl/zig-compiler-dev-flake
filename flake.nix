{
  inputs = {
    nixpkgs.url = "nixpkgs";
    zig.url = "github:silversquirl/zig-flake";
    zig.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs = inputs: let
    devShell = pkgs: let
      zig = inputs.zig.packages.${pkgs.system}.zig_nightly;
      llvm = pkgs.llvmPackages_20;
    in
      pkgs.mkShell {
        packages = with pkgs; [
          # Development tools
          lldb

          # stage3 build tools
          zig
          cmake
          ninja

          # LLVM dependencies
          libxml2
          zlib
          zstd
          llvm.clang
          llvm.clang-unwrapped.dev
          llvm.lld
          llvm.llvm

          # Testing dependencies
          qemu
          wasmtime
        ];

        shellHook = ". ${./shell-hook.bash}";
      };
  in {
    devShells = builtins.mapAttrs (system: pkgs: {default = devShell pkgs;}) inputs.nixpkgs.legacyPackages;
  };
}
