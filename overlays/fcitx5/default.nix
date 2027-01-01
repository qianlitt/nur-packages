final: prev: let
  inherit (import ../../default.nix {pkgs = prev;}) rime-data-tiger;
in {
  rime-data = prev.symlinkJoin {
    name = "rime-data-custom";
    paths = [
      prev.rime-ice
      rime-data-tiger
    ];
  };

  fcitx5-rime = prev.fcitx5-rime.override {
    rimeDataPkgs = [final.rime-data];
  };
}
