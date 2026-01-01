{
  fetchCrateToHome,
  makeConfig,
  hashRegistry,
  sqlite,
  build-index,
  findutils,
  gnused,
  lib,
  symlinkJoin,
}:
{
  lockfile,
  # allow sidestepping the IFD via an output hash
  outputHash ? null,
}:
let
  lockInfo = builtins.fromTOML (builtins.readFile lockfile);
  pkgsToFetch = lib.filter (p: p ? "source") lockInfo.package;
  registries = lib.unique (lib.map (p: p.source) pkgsToFetch);
  attrIfFod = lib.optionalDrvAttr (!isNull outputHash);
in
symlinkJoin {
  name = "cargo-home";
  paths = (lib.map makeConfig registries) ++ (lib.map fetchCrateToHome pkgsToFetch);

  nativeBuildInputs = [
    sqlite
    build-index
    findutils
    gnused
  ];

  postBuild =
    lib.concatMapStringsSep "\n" (
      p:
      let
        # https://doc.rust-lang.org/cargo/reference/registry-index.html#index-files
        cacheTgt =
          if lib.stringLength p.name == 3 then
            "3/${lib.substring 0 1 p.name}"
          else if lib.stringLength p.name < 3 then
            "${toString (lib.stringLength p.name)}"
          else
            "/${lib.substring 0 2 p.name}/${lib.substring 2 2 p.name}";
        cacheFolder = "$out/registry/index/${hashRegistry.${p.source}}/.cache/${cacheTgt}";
        cachePath = "${cacheFolder}/${p.name}";
        srcPath = "$out/registry/src/${hashRegistry.${p.source}}/${p.name}-${p.version}";
        cratePath = "$out/registry/cache/${hashRegistry.${p.source}}/${p.name}-${p.version}.crate";
      in
      ''
        # step 1: fill the index
        if [ ! -f ${cachePath} ]; then
        mkdir -p ${cacheFolder}
        # initialize cache file
        echo -ne '\x03\x02\x00\x00\x00' > ${cachePath}
        echo -ne 'etag: "00000000000000000000000000000000"\x00' >> ${cachePath}
        fi
        echo -ne '${p.version}\x00' >> ${cachePath}
        build-index "${srcPath}/Cargo.toml" ${p.checksum} >> ${cachePath}

        # step 2: tell cargo that the crate is indeed extracted
        # “Og én,” you recite, sing-song, “Til javanissen!” !!
        echo -n '{"v":1}' > ${srcPath}/.cargo-ok
      ''
    ) pkgsToFetch
    + ''
      if [ -n "''${IS_FOD:-}" ]; then
      # todo: this is SLOW, find out if it's due to copying
      find "$out" -type l -exec sed -i "" {} \;
      fi
    '';

  ${attrIfFod "outputHash"} = outputHash;
  ${attrIfFod "outputHashMode"} = "nar";
  env.${attrIfFod "IS_FOD"} = "1";
}
