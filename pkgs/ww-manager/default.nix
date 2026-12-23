{
  lib,
  python3,
  fetchFromGitHub,
}:
python3.pkgs.buildPythonApplication {
  pname = "ww-manager";
  version = "2026-12-22";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "timetetng";
    repo = "wutheringwaves-cli-manager";
    rev = "1a73734f806d7fed158c842ea32dffe211e62d22";
    hash = "sha256-VyKj/pBbHcr652VG5cLWztXgngMSflkmw1K7aqiG8Ok=";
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
}
