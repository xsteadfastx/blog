{
  inputs = {
    flake-utils.url = "github:numtide/flake-utils";
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs =
    { nixpkgs, flake-utils, ... }:
    flake-utils.lib.eachDefaultSystem (
      system:
      let
        pkgs = nixpkgs.legacyPackages.${system};

        site = pkgs.stdenv.mkDerivation {
          pname = "xsteadfastx.org";
          version = "0.1.0";
          src = ./.;
          nativeBuildInputs = [ pkgs.hugo ];
          buildPhase = ''
            runHook preBuild
            # no .git in the store path
            export HUGO_ENABLEGITINFO=false
            hugo --minify --gc --destination build
            # /feed/ is the RSS mirror
            mkdir -p build/feed
            cp build/index.xml build/feed/index.html
            runHook postBuild
          '';
          installPhase = ''
            mkdir -p "$out"
            cp -r build/* "$out/"
          '';
        };
      in
      {
        packages.default = site;
        checks.default = site;
        formatter = pkgs.nixfmt-rfc-style;
        devShells.default = pkgs.mkShell {
          packages = [ pkgs.hugo ];
        };
      }
    );
}
