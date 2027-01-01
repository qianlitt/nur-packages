{
  fetchFromGitHub,
  lib,
  runCommand,
}:
runCommand "rime-data-tiger" {
  src = fetchFromGitHub {
    owner = "zhhmn";
    repo = "huma-rime";
    rev = "fafb978e739fe41d91e02f35290f81c42b5f6162";
    hash = "sha256-ArWf61NsZksOC51daXz8rW8PVI7yOKlWgQBtTEBmdpU=";
  };

  meta = {
    description = "Huma dictionaries and configuration installed into Rime's data directory";
    homepage = "https://github.com/zhhmn/huma-rime";
    # The pinned upstream snapshot does not declare a redistribution license.
    license = lib.licenses.unfree;
    sourceProvenance = [lib.sourceTypes.fromSource];
  };
} ''
  mkdir -p $out/share/rime-data
  cp -r "$src/." "$out/share/rime-data/"
''
