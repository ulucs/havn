tq --file "$1" -o json . | jq --raw-output0 -cM '
def parsedep: {
  name: .key,
  req: (if .value.version then
      (if (.value.version | test("^[0-9]")) then "^\(.value.version)"
      else .value.version
      end)
    else "^*"
    end),
  features: (.value.features // []),
  optional: (.value.optional // false),
  default_features: (if .value["default-features"] == null then true else .value["default-features"] end),
  target: (.target // null),
  kind: .kind,
  package: (.value.package // null)
};
def getdeps: [
  (.dependencies // {} | to_entries[] | . * { kind: "normal" }),
  (.["dev-dependencies"] // {} | to_entries[] | . * { kind: "dev" }),
  (.["build-dependencies"] // {} | to_entries[] | . * { kind: "build" })
];
{
  name: .package.name,
  vers: .package.version,
  deps: (
    [
      (. | getdeps[] | parsedep),
      (.target // {} | to_entries[] | .key as $target | .value | getdeps[] | . * { target: $target } | parsedep)
    ] | sort_by(.name)
  ),
  cksum: "'"$2"'",
  features2: (.features // {}),
  yanked: false,
  rust_version: .package["rust-version"],
  v: 2
}'
