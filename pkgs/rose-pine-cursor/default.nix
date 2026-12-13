{
  rose-pine-cursor,
  runCommand,
}:
runCommand "rose-pine-cursor-${rose-pine-cursor.version}" {
  inherit (rose-pine-cursor) meta;
} ''
  mkdir -p "$out/share/icons"
  ln -s "${rose-pine-cursor}/share/icons/BreezeX-RosePine-Linux" \
    "$out/share/icons/rose-pine-cursor"
''
