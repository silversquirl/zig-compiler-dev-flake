# Zig compiler development flake

This is my personal Nix flake for working on the Zig compiler.
It provides a single devshell that includes all of Zig's dependencies, some development tools, and a
number of shell aliases for common commands used during the compiler development process.

## Usage

You can use this flake in two ways:

1. Run it directly from github, with `nix develop github:silversquirl/zig-compiler-dev-flake`
   This is simple and easy, but inflexible as you can't edit the flake to suit your own needs.

2. Clone it somewhere near your Zig source tree and run `nix develop path/to/zig-compiler-dev-flake`.
   This allows you to modify the flake to add aliases or change default options.
   Personally, I clone Zig inside the flake repo, which means I can simply run `nix develop ..`.
   This also works well with git worktrees, and the `.gitignore` is set up to work well for this usage pattern.

The devshell contains a number of useful commands and aliases, which you should see a short summary for on startup.
For more detailed help, see the next section.

## Command Reference

This flake's devshell provides several helpful commands for common tasks during compiler development.

### `build-zig3`

This is the first command you should run after setting up the flake. It builds Zig from source using
a nightly build of Zig, and links it to nixpkgs' copy of LLVM.
This circumvents the lengthy bootstrapping process, though it does still take a while to link.

The Zig compiler built by this command is commonly referred to as "stage 3". It is the compiler you
will use to build your development compiler ("stage 4"), and shouldn't need to be rebuilt very often.

### `build`

Builds the stage4 compiler.
This is effectively an alias for `zig3 build`, however it also passes a number of default options (which can be overridden):

- `-Dno-lib`, to avoid pointlessly copying the `lib` directory into `zig-out`.
- `-Dno-langref`, to avoid pointlessly building the language reference.
- `-Ddebug-extensions`, which enables the debugging extensions that allow things like dumping AIR and ZIR.
- `-Denable-llvm`, to link against LLVM.
- `-Dconfig_h=build/config.h`, which points Zig at the config file that tells it where to find LLVM.

### `build-incremental`

Alias for `build -dno-bin -fincremental --watch`. Use this to rapidly iterate on compile errors.

### `build4`

Same as `build`, but uses `zig4` instead of `zig3`.
Use this for running tests, eg. `build4 -Dskip-non-native test-cases test-std`.

You should rarely need to build the compiler itself using this command.

### `zig3`

Runs the stage 3 compiler built by `build-zig3`. Alias for `build/stage3/bin/zig`.

In most cases, you should use `build` instead of calling this command directly.

### `zig4`

Runs the stage 4 compiler built by `build`. Alias for `zig-out/bin/zig`.

You can use this for things like running simple test cases for debugging purposes, eg. `zig4 build-obj foo.zig`.
