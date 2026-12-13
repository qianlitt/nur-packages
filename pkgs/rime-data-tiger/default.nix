{
  runCommand,
  huma-rime,
}:
runCommand "huma-rime-rime-data" {
  meta = {
    description = "Huma dictionaries and configuration installed into Rime's data directory";
    inherit (huma-rime.meta) homepage license sourceProvenance;
  };
} ''
  mkdir -p $out/share/rime-data
  cp -r ${huma-rime}/. $out/share/rime-data/
''
