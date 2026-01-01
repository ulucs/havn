{
  dlPackage,
  hashRegistry,
  runCommand,
}:
{
  name,
  version,
  source,
  ...
}@package:
let
  crate = dlPackage package;
in
runCommand "${name}-${version}-home"
  {
    env.REGISTRY_FOLDER = hashRegistry.${source};
  }
  ''
    mkdir -p $out/registry/cache/$REGISTRY_FOLDER
    mkdir -p $out/registry/src/$REGISTRY_FOLDER/${name}-${version}

    cp ${crate} $out/registry/cache/$REGISTRY_FOLDER/${name}-${version}.crate
    tar -xzf ${crate} -C $out/registry/src/$REGISTRY_FOLDER/${name}-${version} --strip-components=1
  ''
