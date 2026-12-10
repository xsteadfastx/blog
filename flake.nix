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
            # Processed images land in the resourceDir (resources/_gen): 4181 files,
            # 321 MB — measured. In a build that directory is throwaway, so every
            # deploy re-encoded all of them (2 minutes here, 27 on the small host
            # that publishes). The publishing host exposes a persistent directory
            # to the sandbox; anywhere else this is absent and Hugo keeps its
            # default. Measured: cold 2m09s, warm 0.85s.
            if [ -d /var/cache/xsteadfastx-blog/resources ]; then
              export HUGO_RESOURCEDIR=/var/cache/xsteadfastx-blog/resources
            fi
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
        smoke = pkgs.runCommand "site-smoke-test" { nativeBuildInputs = [ pkgs.jq ]; } ''
          test -s ${site}/index.html
          grep -q 'xsteadfastx' ${site}/index.html
          test -s ${site}/index.json
          # the search index is built from one range over all pages; a stale or
          # doubly rendered file would let the search page show every hit twice
          # and nobody would notice until a reader complained
          test "$(jq 'length - ([.[].permalink] | unique | length)' ${site}/index.json)" -eq 0
          test -s ${site}/feed/index.html
          test -s ${site}/fonts/SpaceMono-Regular.woff2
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
        notebookPython = pkgs.python3.withPackages (ps: [
          ps.nbconvert
          ps.ipykernel
        ]);

        notebookKernel = pkgs.runCommand "notebook-kernel" { } ''
          mkdir -p $out/kernels/python3
          cat >$out/kernels/python3/kernel.json <<'JSON'
          {
            "argv": [ "python3", "-m", "ipykernel_launcher", "-f", "{connection_file}" ],
            "display_name": "Python 3 (site)",
            "language": "python"
          }
          JSON
        '';

        notebooks = pkgs.writeShellApplication {
          name = "notebooks";
          runtimeInputs = with pkgs; [
            # nbconvert and the kernel in one interpreter: jupyter_client starts the
            # kernel with the interpreter that runs nbconvert, so both have to be the
            # same python or the kernel dies on `No module named ipykernel_launcher`.
            # It carries the standard library and nothing else — a notebook that
            # imports more has to be executed in a shell that has it (see the header
            # of scripts/notebooks); guessing dependencies in Nix would be the
            # opposite of reproducible.
            notebookPython
            # a kernelspec of our own: the one ipykernel ships calls `python`, which
            # resolves to a bare interpreter that cannot import it
            notebookKernel
            coreutils
            gnugrep
            gnused
            gawk
            findutils
          ];
          text =
            builtins.replaceStrings
              [ "@plot@" "@kernels@" ]
              [
                "${./scripts/notebook_plots.py}"
                "${notebookKernel}"
              ]
              (builtins.readFile ./scripts/notebooks);
        };

        # what you run after writing a post: render its notebook, pull a poster for
        # its embeds. Authoring only — network and a kernel live on your machine.
        post = pkgs.writeShellApplication {
          name = "post";
          runtimeInputs = with pkgs; [
            embed-posters
            notebooks
            coreutils
            gnugrep
          ];
          text = builtins.readFile ./scripts/post;
        };

        # hugo new in the layout this site needs, then the post step
        new = pkgs.writeShellApplication {
          name = "new";
          runtimeInputs = with pkgs; [
            hugo
            post
            coreutils
          ];
          text = builtins.replaceStrings [ "@config@" ] [ "${siteConfig}" ] (builtins.readFile ./scripts/new);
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
          inherit
            embed-posters
            notebooks
            post
            new
            ;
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
