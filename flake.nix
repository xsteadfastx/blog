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
        packages.default = site;
        checks.default = site;
        checks.pre-commit-check = preCommitGen.pre-commit-check;
        inherit (preCommitGen) formatter;
        devShells.default = preCommitGen.devShell;
      }
    );
}
