{
  buildHome,
  cargo,
  lndir,
  stdenv,
  lib,
}:
lib.extendMkDerivation {
  # how do we make this user-modifiable in the simplest way possible?
  constructDrv = stdenv.mkDerivation;
  # our special arguments
  excludeDrvArgNames = [
    "lockfile"
    "cargoFile"
    "cargoContents"
    "cargoCommand"
    "profile"
    "installMode"
    "rustDependencies"
    "homeOutputHash"
  ];
  extendDrvArgs =
    finalAttrs:
    {
      # the standard mkDerivation arguments
      src,
      pname ? cargoContents.package.name,
      version ? cargoContents.package.version,
      # arguments to extend
      env ? { },
      nativeBuildInputs ? [ ],
      # our own arguments
      lockfile ? "${src}/Cargo.lock",
      cargoFile ? "${src}/Cargo.toml",
      cargoContents ? builtins.fromTOML (builtins.readFile cargoFile),
      # these probably need a better API
      cargoCommand ? "build",
      profile ? "release",
      # use "target" for installing the cargo build targets
      # or "bin" for creating a /bin directory with executables
      installMode ? "bin",
      rustDependencies ? [ ],
      homeOutputHash ? null,
      ...
    }:
    {
      inherit pname version src;

      env = env // {
        CARGO_HOME = buildHome {
          inherit lockfile;
          outputHash = homeOutputHash;
        };
        inherit installMode;
      };

      nativeBuildInputs = nativeBuildInputs ++ [
        cargo
        lndir
      ];

      configurePhase = ''
        runHook preConfigure
        mkdir -p target
        depPaths=(${lib.concatStringsSep " " rustDependencies})
        for dep in ''${depPaths[@]}; do
          lndir "$dep" target
        done
        runHook postConfigure
      '';

      buildPhase = ''
        runHook preBuild
        cargo ${cargoCommand} --profile "${profile}" --package "${pname}@${version}"
        runHook postBuild
      '';

      installPhase = ''
        runHook preInstall
        mkdir $out
        case "$installMode" in
          # todo: there should be some stuff inside the target folder we can delete.
          # .d and .o files are some foremost targets, along with the incremental folder.
          # Or copy only the "required" files? Although Cargo likes triggering rebuilds for a lot of things:
          # dependencies' dependencies or even pre-compiled dependencies' build scripts 
          "target") cp -r target/. "$out";;
          "bin")
          mkdir "$out/bin"
          # figure out the whole path later
          cp target/**/"${pname}" "$out/bin";;
        esac
        runHook postInstall
      '';
    };
}
