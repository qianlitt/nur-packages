{
  fetchFromGitHub,
  lib,
}:
(fetchFromGitHub {
  name = "huma-rime";
  owner = "zhhmn";
  repo = "huma-rime";
  rev = "fafb978e739fe41d91e02f35290f81c42b5f6162";
  hash = "sha256-ArWf61NsZksOC51daXz8rW8PVI7yOKlWgQBtTEBmdpU=";
}).overrideAttrs {
  meta = {
    description = "Huma input method configuration and dictionaries for Rime";
    homepage = "https://github.com/zhhmn/huma-rime";
    # The pinned upstream snapshot does not declare a redistribution license.
    license = lib.licenses.unfree;
    sourceProvenance = [lib.sourceTypes.fromSource];
  };
}
