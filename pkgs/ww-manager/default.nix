{
  lib,
  python3,
  fetchFromGitHub,
}:
python3.pkgs.buildPythonApplication (finalAttrs: {
  pname = "ww-manager";
  version = "2.5.7";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "timetetng";
    repo = "wutheringwaves-cli-manager";
    tag = "v${finalAttrs.version}";
    hash = "sha256-qZW3dynxhGM2N7BjzoWQpl3n5qla3DLB5kegJCKQeFM=";
  };

  build-system = with python3.pkgs; [
    hatchling
  ];

  dependencies = with python3.pkgs; [
    typer
    rich
    typing-extensions
    prompt-toolkit
  ];

  pythonImportsCheck = ["ww_manager.cli"];

  meta = with lib; {
    description = "《鸣潮》命令行 CLI 管理器";
    homepage = "https://github.com/timetetng/wutheringwaves-cli-manager";
    license = licenses.mit;
    mainProgram = "ww";
  };
})
