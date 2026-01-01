# havn

 havn is a developer experience focused Nix library for building with Cargo.

## Why?

There exist many great alternatives in this space, namely crane, crate2nix, and the trusty `buildRustPackage`. But havn is written to scratch a very specific itch and achieve these goals:

- Providing a simple API, without requiring generated code
- Having per-crate derivations, to utilize `defaultCrateOverrides` and limit build sizes
- Avoiding duplicating Cargo's functionality

## Features

### Home-making

Instead of vendoring with Cargo, havn provides a fake `CARGO_HOME`. Cargo's build logic differs between normal and vendored builds in some edge cases, so having a pre-built `CARGO_HOME` reduces the differences between nix-powered builds and running `cargo build` inside the developer's shell. The home folder can be derived directly from a lockfile:

```{nix}
havn.buildHome {
  lockfile = ./Cargo.lock;
}
```

If you're packaging code that's not native to your repository, building the home folder will require an import-from-derivation. For easier packaging, `buildHome` also accepts an `outputHash` to convert the derivation into a fixed-output derivation; which will allow other derivations (such as `mkCargoDerivation`) to consume it while staying Hydra-compatible:

```{nix}
let
  cargoSrc = fetchFromGitHub {
    owner = "rust-lang";
    repo = "cargo";
    tag = "0.89.0";
    hash = "sha256-R0cxw/f0AsckT3jMMz8KpvZtg3dzYs9QMZOQFDTwLRw=";
  };
in havn.buildHome {
  lockfile = "${cargoSrc}/Cargo.lock";
  outputHash = "sha256-UtisoPy1601PZ48Q5RVndugC2Po0OEPY2QV1JfVj+UA=";
}
```

This function isn't intended to be used by end users, but by havn functions instead.

### Packaging

havn can act as a replacement to `buildRustPackage` thanks to the fixed-output version of `buildHome`:

```{nix}
havn.mkCargoDerivation (final: {
  pname = "cargo";
  version = "0.89.0";
  src = fetchFromGitHub {
    owner = "rust-lang";
    repo = final.pname;
    tag = final.version;
    hash = "sha256-R0cxw/f0AsckT3jMMz8KpvZtg3dzYs9QMZOQFDTwLRw=";
  };

  buildInputs = [ openssl pkg-config ];
  homeOutputHash = "sha256-UtisoPy1601PZ48Q5RVndugC2Po0OEPY2QV1JfVj+UA=";
})
```

This functionality is intended to create a simple way of packaging applications built with havn, in cases where Hydra compatibility is desired.

## Roadmap to 1.0.0

- [ ] `havn.buildRust`: Consume the `unit-graph` from Cargo to produce a package set, and build all crates inside their own derivation
- [ ] Cross-compilation, without requiring any manual tinkering if possible
- [ ] Throw together a flake for examples and tests
