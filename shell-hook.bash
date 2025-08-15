zig_root="$(git rev-parse --show-toplevel)"
: "${zig_root:=$PWD}"

_color_print() {
    local -A colors=(
        [red]=31
        [green]=32
        [yellow]=33
    )
    local color="${colors[$1]}"
    shift
    if [ -t 1 ]; then
        printf '\e[%dm%s\e[0m\n' "$color" "$*"
    else
        printf '%s\n' "$*"
    fi
}

if ! [ -e "$zig_root/stage1/zig1.wasm" ]; then
    _color_print red 'Not in Zig repo! Please run inside a valid Zig source tree.' >&2
    exit 1
fi

_zig_build_with_defaults() {
    # Parse args
    local -A set_opts=()
    for arg; do
        case "$arg" in
        -D*) set_opts[${arg%%=*}]=1 ;;
        esac
    done

    # Set defaults
    local -a defaults=(
        no-lib no-langref debug-extensions enable-llvm
        "config_h=$zig_root/build/config.h"
    )
    for opt in "${defaults[@]}"; do
        if [[ -z "${set_opts[-D${opt%%=*}]}" ]]; then
            set -- "$@" "-D$opt"
        fi
    done

    # Run the command
    "$@"
}

export ZIG_LIB_DIR="$zig_root/lib"
zig3() { "$zig_root/build/stage3/bin/zig" "$@"; }
zig4() { "$zig_root/zig-out/bin/zig" "$@"; }
build() { _zig_build_with_defaults zig3 build "$@"; }
build-incremental() { build -Dno-bin -fincremental --watch "$@"; }
build4() { _zig_build_with_defaults zig4 build "$@"; }

build-zig3() {
    cmake -B "$zig_root/build" -S "$zig_root" -GNinja -DCMAKE_BUILD_TYPE=RelWithDebInfo
    cmake --build "$zig_root/build" --target libzigcpp.a
    _zig_build_with_defaults zig build -p build/stage3 -Doptimize=ReleaseFast -Denable-llvm
}

cat >&2 <<EOF
Command reference:

    build-zig3          Build a stage3 compiler binary
    zig3                Alias for the stage3 compiler (build/stage3/bin/zig)
    zig4                Alias for the stage4 compiler (zig-out/bin/zig)
    build               Alias for 'zig3 build', with some default arguments
    build-incremental   Alias for 'build -Dno-bin -fincremental --watch'
    build4              Alias for 'zig4 build', with some default arguments

EOF
if ! [ -e "$zig_root/build/stage3/bin/zig" ]; then
    _color_print yellow "You don't yet have a stage3 compiler binary. Run 'build-zig3' to build one." >&2
fi
