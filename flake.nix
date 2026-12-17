{
  description = "cqfd - wrap commands in controlled Docker containers";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = { self, nixpkgs, flake-utils }:
    flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = nixpkgs.legacyPackages.${system};
      in
      {
        packages = {
          cqfd = pkgs.stdenvNoCC.mkDerivation rec {
            pname = "cqfd";
            version = "5.10.2";

            src = pkgs.fetchFromGitHub {
              owner = "savoirfairelinux";
              repo = "cqfd";
              rev = "v${version}";
              hash = "sha256-UUtb04A5PmdBEb2XSyeJWcSKl28VTWPdF2sUjj4J2t8=";
            };

            nativeBuildInputs = [
              pkgs.asciidoctor
              pkgs.installShellFiles
            ];

            dontConfigure = true;

            buildPhase = ''
              runHook preBuild
              make doc
              runHook postBuild
            '';

            installPhase = ''
              runHook preInstall

              install -Dm0755 cqfd "$out/bin/cqfd"

              install -Dm0644 AUTHORS CHANGELOG.md LICENSE README.md \
                -t "$out/share/doc/cqfd"

              install -Dm0644 samples/* -t "$out/share/cqfd/samples"

              installManPage cqfd.1.gz cqfdrc.5.gz

              installShellCompletion --bash --name cqfd bash-completion
              installShellCompletion --zsh --name _cqfd ${./completions/_cqfd}

              runHook postInstall
            '';

            meta = with pkgs.lib; {
              description = "A tool to wrap commands in controlled Docker containers";
              homepage = "https://github.com/savoirfairelinux/cqfd";
              license = licenses.gpl3Plus;
              platforms = platforms.unix;
              mainProgram = "cqfd";
            };
          };

          default = self.packages.${system}.cqfd;
        };

        apps.default = {
          type = "app";
          program = "${self.packages.${system}.cqfd}/bin/cqfd";
        };

        devShells.default = pkgs.mkShell {
          packages = [ self.packages.${system}.cqfd ];
        };
      }) // {
        overlays.default = final: prev: {
          cqfd = self.packages.${final.system}.cqfd;
        };
      };
}
