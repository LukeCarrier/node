{
  description = "Node.js development environment";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/release-25.11";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = { self, nixpkgs, flake-utils }:
    flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = nixpkgs.legacyPackages.${system};
        lib = pkgs.lib;
      in {
        devShells.default = pkgs.mkShell {
          buildInputs = with pkgs; [
            # Required toolchain (per BUILDING.md)
            gcc12  # GCC >= 12.2
            gnumake  # GNU Make 3.81 or newer
            python3  # Supported Python version
            python3Packages.pip  # For test coverage
            python3Packages.six

            # Build system tools
            pkg-config
            ccache
            ninja

            # Core Node.js dependencies (per BUILDING.md)
            zlib
            openssl
            libuv
            nghttp2
            c-ares
            brotli
            icu  # For Intl (ECMA-402) support

            # Optional but recommended
            nasm  # NetWide Assembler for OpenSSL asm modules

            # Development and debugging tools
            gdb
            valgrind
            clang-tools
            bear  # For compile_commands.json generation

            # Documentation tools
            which  # Required by some build scripts

            # Platform-specific tools (Linux/Unix)
            strace
            perf-tools

            # Memory analysis
            libatomic  # Required for Node.js 25+ binaries
          ] ++ lib.optionals pkgs.stdenv.isLinux [
            # Linux-specific tools
            util-linux  # For various utilities
          ] ++ lib.optionals pkgs.stdenv.isDarwin [
            # macOS-specific requirements (Xcode tools handled by system)
          ];

          shellHook = ''
            echo "🚀 Node.js development environment loaded!"
            echo "📋 Available build commands:"
            echo "   ./configure [options]  - Configure Node.js build"
            echo "   make -j$(nproc)        - Build Node.js"
            echo "   make test-only         - Run tests quickly"
            echo "   make test              - Full test suite with linting"
            echo ""
            echo "🔧 Toolchain versions:"
            echo "   GCC: $(gcc --version | head -n1)"
            echo "   Python: $(python3 --version)"
            echo "   Make: $(make --version | head -n1)"
            echo ""

            # Set up ccache for faster rebuilds
            export CCACHE_DIR=$PWD/.ccache
            mkdir -p "$CCACHE_DIR"
            export CC="ccache gcc"
            export CXX="ccache g++"

            # Set up Python (required by build system)
            export PYTHON=${pkgs.python3}/bin/python3

            # Set memory requirements warning
            echo "💾 Note: Building Node.js requires at least 8GB RAM for parallel builds"
            echo "    Consider using 'make -j2' or 'make -j1' if you have limited memory"
            echo ""
          '';
        };
      });
}
