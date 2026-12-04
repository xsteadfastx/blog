{
  inputs = {
    flake-utils.url = "github:numtide/flake-utils";
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    pre-commit.url = "git+https://git.xsfx.dev/xsteadfastx/pre-commit-nix.git";
    pre-commit.inputs.pre-commit-hooks.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs =
    {
      self,
      nixpkgs,
      flake-utils,
      pre-commit,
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
          # nixpkgs convention: 0-unstable-<date of the source>
          version = "0-unstable-${self.lastModifiedDate or "unknown"}";
          src = ./.;
          nativeBuildInputs = [ pkgs.hugo ];
          buildPhase = ''
            runHook preBuild
            cp '${siteConfig}' hugo.toml
            # no .git in the store path
            export HUGO_ENABLEGITINFO=false
            hugo --minify --gc --destination build
            # /feed/ is a mirror for subscribers from the WordPress/Pelican
            # days. Proper fix is a 301 in the webserver, not a copied file —
            # until the deploy path is settled this keeps the old URL alive.
            mkdir -p build/feed
            cp build/index.xml build/feed/index.html
            runHook postBuild
          '';
          installPhase = ''
            mkdir -p "$out"
            cp -r build/* "$out/"
          '';
        };

        # a broken build can silently produce empty output; assert the shape
        smoke = pkgs.runCommand "site-smoke-test" { } ''
          test -s ${site}/index.html
          grep -q 'xsteadfastx' ${site}/index.html
          test -s ${site}/index.json
          test -s ${site}/feed/index.html
          test -s ${site}/fonts/IBMPlexMono-Medium.woff2
          test -n "$(find ${site} -name index.html -print -quit)"
          # third-party frames must not be requested before a click
          ! grep -rqE '<iframe[^>]* src="https?://' --include=*.html ${site}
          grep -rq 'data-src="https' --include=*.html ${site}
          # every poster that exists must reach the site: nix only builds
          # tracked files, and a missing poster falls back to the plain plate
          # without an error, so nothing else would notice
          test "$(find ${site}/posters -name '*.webp' | wc -l)" -eq \
            "$(find ${./static/posters} -name '*.webp' | wc -l)" 2>/dev/null ||
            test ! -d ${./static/posters}
          touch $out
        '';

        # Building a poster needs the network, so it can never be part of the
        # site build. Wrapped here anyway, so it comes with its tools and is
        # shellchecked: nix run .#embed-posters -- content/posts/foo/index.md
        embed-posters = pkgs.writeShellApplication {
          name = "embed-posters";
          runtimeInputs = with pkgs; [
            yt-dlp
            ffmpeg
            coreutils
            gnugrep
            gnused
            gawk
            findutils
          ];
          text = builtins.readFile ./scripts/embed-posters;
        };

        # Renders content/posts/*/index.ipynb to index.md. Runs when you write a
        # notebook, never in the build: nbconvert brings Jupyter along.
        notebooks = pkgs.writeShellApplication {
          name = "notebooks";
          runtimeInputs = with pkgs; [
            python3Packages.nbconvert
            python3
            coreutils
            gnugrep
            gnused
            gawk
            findutils
          ];
          text = builtins.replaceStrings [ "@plot@" ] [ "${./scripts/notebook_plots.py}" ] (
            builtins.readFile ./scripts/notebooks
          );
        };

        preCommitGen = pre-commit.lib.generate {
          inherit pkgs system;
          src = ./.;
          extra = {
            hooks = {
              # typos is an English spell checker: on 1074 German posts it
              # reports thousands of false positives, and once the vendored
              # JS/CSS is excluded it only ever sees three files. The
              # commit-message hook stays, those are written in English.
              typos.enable = false;
            };
          };
          extraPackages = [
            pkgs.git
            pkgs.hugo
          ];
          extraShellHook = ''
            echo "xsteadfastx.org devshell"
            # hugo.toml is generated from Nix — link it into the workspace
            ln -sfn '${siteConfig}' hugo.toml
          '';
        };
      in
      {
        packages = {
          default = site;
          inherit embed-posters notebooks;
        };
        checks = {
          default = site;
          inherit smoke;
          inherit (preCommitGen) pre-commit-check;
        };
        inherit (preCommitGen) formatter;
        devShells.default = preCommitGen.devShell;
      }
    );
}
