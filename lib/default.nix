{
  newScope,
  fetchurl,
  runCommand,
  writers,
  lib,
  jq,
  symlinkJoin,
  writeShellApplication,
  tomlq,
  sqlite,
  stdenv,
  cargo,
  lndir,
  findutils,
  gnused,
}:
lib.makeScope newScope (self: {
  registryDls = {
    "registry+https://github.com/rust-lang/crates.io-index" = "https://static.crates.io/crates";
  };

  # soon to be replaced by an actual rust binary to calculate the hash
  hashRegistry = {
    "registry+https://github.com/rust-lang/crates.io-index" = "index.crates.io-1949cf8c6b5b557f";
  };

  /**
    Download a crate using its lock definition

    # Example

    ```nix
    dlPackage {
      name = "cargo";
      version = "0.93.0";
      source = "registry+https://github.com/rust-lang/crates.io-index";
      checksum = "000000000000000000000";
      dependencies = []; # ignored
    }
    ```
  */
  dlPackage = self.callPackage ./dlPackage.nix { };

  /**
    Download a crate using its lock definition, and place it where it would go inside CARGO_HOME

    # Example

    ```nix
    fetchCrateToHome {
      name = "cargo";
      version = "0.93.0";
      source = "registry+https://github.com/rust-lang/crates.io-index";
      checksum = "000000000000000000000";
      dependencies = []; # ignored
    }
    ```
  */
  fetchCrateToHome = self.callPackage ./fetchCrateToHome.nix { };

  /**
    Create the "cached" config.json's for a registry inside CARGO_HOME
  */
  makeConfig = self.callPackage ./makeConfig.nix { };

  /**
    A jq script to convert dependencies' Cargo.toml files into the representation required in cargo registries,
    which are then used to pre-fill the the "cache" inside CARGO_HOME
  */
  build-index = self.callPackage ./build-index.nix { };

  /**
    Given a Cargo lockfile, recreate CARGO_HOME so that Cargo can build without needing internet access

    There is an option to provide an `outputHash` to convert the produced derivation into a FOD, which is useful
    for packaging.
  */
  buildHome = self.callPackage ./buildHome.nix { };

  # todo: convert into extendMkDerivation
  mkCargoDerivation = self.callPackage ./mkCargoDerivation.nix { };
})
