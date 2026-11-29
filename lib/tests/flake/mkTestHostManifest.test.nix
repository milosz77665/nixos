{ lib, localLib }:
let
  configuration = system: { pkgs.stdenv.hostPlatform.system = system; };
  configurations = {
    nixosConfigurations.workstation = configuration "x86_64-linux";
    homeConfigurations = {
      armLinux = configuration "aarch64-linux";
      armMac = configuration "aarch64-darwin";
      intelMac = configuration "x86_64-darwin";
    };
    nixOnDroidConfigurations.phone = { };
  };
  manifest =
    hosts:
    localLib.flake.mkTestHostManifest {
      inherit lib;
      configurations = hosts;
    };
  unsupportedManifest = manifest (
    configurations
    // {
      homeConfigurations.unsupported = configuration "unsupported-system";
    }
  );
in
{
  "test flake.mkTestHostManifest: derives names, runners and installables without building droid" = {
    expr = manifest configurations;
    expected = {
      configurations = {
        nixosConfigurations = [ "workstation" ];
        homeConfigurations = [
          "armLinux"
          "armMac"
          "intelMac"
        ];
        nixOnDroidConfigurations = [ "phone" ];
      };
      builds.include = [
        {
          kind = "NixOS";
          host = "workstation";
          runner = "ubuntu-latest";
          installable = "nixosConfigurations.workstation.config.system.build.toplevel";
        }
        {
          kind = "Home Manager";
          host = "armLinux";
          runner = "ubuntu-24.04-arm";
          installable = "homeConfigurations.armLinux.activationPackage";
        }
        {
          kind = "Home Manager";
          host = "armMac";
          runner = "macos-26";
          installable = "homeConfigurations.armMac.activationPackage";
        }
        {
          kind = "Home Manager";
          host = "intelMac";
          runner = "macos-15-intel";
          installable = "homeConfigurations.intelMac.activationPackage";
        }
      ];
    };
  };

  "test flake.mkTestHostManifest: rejects systems without a runner" = {
    expr = (builtins.tryEval (builtins.deepSeq unsupportedManifest true)).success;
    expected = false;
  };
}
