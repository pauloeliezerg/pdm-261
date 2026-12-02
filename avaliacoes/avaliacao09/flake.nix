{
  description = "Ambiente de desenvolvimento Flutter para Android";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-24.11";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = { self, nixpkgs, flake-utils }:
    flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = import nixpkgs {
          inherit system;
          config = {
            android_sdk.accept_license = true;
            allowUnfree = true;
          };
        };

        # Compõe um Android SDK com as versões que você precisa
        androidComposition = pkgs.androidenv.composeAndroidPackages {
          buildToolsVersions = [ "34.0.0" "33.0.1" "28.0.3" ]; # adicionado 33.0.1
          platformVersions = [ "34" "28" ];
          # ABIs das imagens de sistema — x86_64 para rodar no PC (rápido)
          abiVersions = [ "x86_64" ];
          # habilita imagens de sistema e o emulador
          includeSystemImages = true;
          systemImageTypes = [ "google_apis" ]; # ou "google_apis_playstore"
          includeEmulator = true;
        };
        androidSdk = androidComposition.androidsdk;

      in {
        devShell = with pkgs; mkShell rec {
          # Variável essencial para o Flutter encontrar o Android SDK
          ANDROID_SDK_ROOT = "${androidSdk}/libexec/android-sdk";
          LD_LIBRARY_PATH = "${pkgs.lib.makeLibraryPath [ pkgs.vulkan-loader pkgs.libGL ]}";

          buildInputs = [
            flutter
            androidSdk
            jdk17
            qemu_kvm
          ];
        };
      });
}
