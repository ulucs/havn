{
  fetchurl,
  registryDls,
}:
{
  name,
  version,
  source,
  checksum,
  ...
}:
fetchurl {
  name = "${name}-${version}.crate";
  url = "${registryDls.${source}}/${name}/${version}/download";
  sha256 = checksum;
}
