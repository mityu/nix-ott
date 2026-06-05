{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-parts.url = "github:hercules-ci/flake-parts";
  };

  outputs =
    inputs@{ flake-parts, ... }:
    flake-parts.lib.mkFlake { inherit inputs; } {
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "aarch64-darwin"
        "x86_64-darwin"
      ];
      perSystem =
        {
          pkgs,
          lib,
          ...
        }:
        {
          packages.default =
            let
              ott =
                # TODO: Build Ott auxiliary files for Coq (opt-in/out?)
                { fetchFromGitHub, stdenv }:
                stdenv.mkDerivation rec {
                  pname = "ott";
                  version = "0.34";

                  src = fetchFromGitHub {
                    owner = "ott-lang";
                    repo = "ott";
                    rev = version;
                    hash = "sha256-S6EMQgEBrtXB9hTM7x6irZPsI9c9JHeuCk/9pcpQMNg=";
                  };

                  nativeBuildInputs = [
                    pkgs.ocaml
                  ]
                  ++ (with pkgs.ocamlPackages; [
                    ocamlbuild
                    findlib # provides ocamlfind
                    ocamlgraph
                    pprint
                    menhir
                  ]);

                  buildPhase = ''
                    runHook preBuild
                    make
                    runHook postBuild
                  '';

                  installPhase = ''
                    runHook preInstall

                    mkdir -p $out
                    find ./bin -type f -exec install -Dm755 "{}" "$out/{}" \;

                    runHook postInstall
                  '';

                  meta = with lib; {
                    description = "The Ott tool for writing definitions of programming languages and calculi";
                    homepage = "https://www.cl.cam.ac.uk/~pes20/ott/top2.html";
                    downloadPage = "https://github.com/ott-lang/ott";
                    mainProgram = "ott";
                    license = licenses.bsd3;
                    platform = platforms.unix;
                  };
                };
            in
            pkgs.callPackage ott { };
        };
    };
}
