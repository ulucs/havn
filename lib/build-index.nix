{
  jq,
  tomlq,
  writeShellApplication,
}:
writeShellApplication {
  name = "build-index";
  text = builtins.readFile ./buildIndex.sh;
  runtimeInputs = [
    jq
    tomlq
  ];
}
