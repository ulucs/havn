{
  jq,
  tomlq,
  registryDls,
  hashRegistry,
  runCommand,
}:
index:
runCommand "${index}-config"
  {
    nativeBuildInputs = [ jq ];
    passAsFile = [ "value" ];
    value = builtins.toJSON {
      dl = registryDls.${index};
    };
  }
  ''
    mkdir -p "$out/registry/index/${hashRegistry.${index}}"
    jq . "$valuePath" > "$out/registry/index/${hashRegistry.${index}}/config.json"
  ''
