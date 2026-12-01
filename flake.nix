{
  inputs = {
    flake-utils.url = "github:numtide/flake-utils";
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs =
    {
      nixpkgs,
      flake-utils,
      ...
    }:
    flake-utils.lib.eachDefaultSystem (
      system:
      let
        pkgs = nixpkgs.legacyPackages.${system};

        # Site config — single source of truth in Nix; hugo.toml is generated.
        hugoConfig = {
          baseURL = "https://xsteadfastx.org/";
          locale = "de-de";
          title = "xsteadfastx";
          theme = "xsfx";
          enableGitInfo = true;
          author.name = "Marvin Preuss";
          permalinks.posts = "/:year/:month/:day/:slug/";
          outputs.home = [
            "HTML"
            "RSS"
            "JSON"
          ];
          params = {
            AuthorName = "Marvin Preuss";
            locallinks = [
              "search"
              "impressum"
              "all"
            ];
            sociallinks = {
              github = "https://github.com/xsteadfastx/";
              rss = "https://xsteadfastx.org/index.xml";
            };
            description = "they made me do it";
            images = [ "/images/xsfxmarat1000.png" ];
          };
          markup = {
            goldmark.renderer.unsafe = true;
            highlight.style = "algol";
          };
        };
        siteConfig = (pkgs.formats.toml { }).generate "hugo.toml" hugoConfig;

        site = pkgs.stdenv.mkDerivation {
          pname = "xsteadfastx.org";
          version = "0.1.0";
          src = ./.;
          nativeBuildInputs = [ pkgs.hugo ];
          buildPhase = ''
            runHook preBuild
            cp '${siteConfig}' hugo.toml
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
