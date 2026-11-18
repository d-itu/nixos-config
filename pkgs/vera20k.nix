{
  lib,
  runCommand,
  writeShellScript,
  wayland,
  libxkbcommon,
  vulkan-loader,
  curl,

  vera20k-unwrapped,
}:
let
  assets = {
    "expandmd01.mix" = "DApk50G97Nw4Q6C+trsfWKot9bhus7xKlTgh7Jjz1uw=";
    "langmd.mix" = "6mCNyjEs1ZNz8SHRZLO/TOwEcvRg9r8dEjhQCVljfIg=";
    "language.mix" = "MDRczEGrmNIly4fI6oYp64yxRnzg1/Fd6H+zB0JIAeY=";
    "maps01.mix" = "uQk8nvfvwdJMYlkZb76QyLeKFdCvJ8k8EuHHVeUZbXQ=";
    "maps02.mix" = "j/YShPcmpndgVjx6J4yQNP9EuqXKhqZ5Dt3rJzMBsR8=";
    "mapsmd03.mix" = "bDagrwXi6fhpZzCMd8+Q+umXbZIOMgqti55KoumehqM=";
    "movies01.mix" = "ESHEiZtPl4v526u/wXdr4JJTstV24RgqgGfsOtXJ1/w=";
    "movies02.mix" = "4OE8NLG4KZuRmDF6xydsStd5DNiZbsBqslSJ8l6DhkM=";
    "movmd03.mix" = "JpWdeQzx8/qYsHimtYptbLMWe+RJUUW2WtL4U6Sl73E=";
    "multi.mix" = "wEC87eF2Z30Pq6L4aL5tUn/6LUfg//LgSAJcCupinPw=";
    "multimd.mix" = "/0E4upX379i97RQ0L8kIK5nEfkPCWrGCNuTuoUG0iOk=";
    "ra2.mix" = "iWqLZPnxu4rV4Lxk/AuOqMhBEklHYeoaQ0eNEMXvmRQ=";
    "ra2md.mix" = "adiG3vrZEU3UQKATs2TIwATjabUiHRiJlXtJ0ABYVZ0=";
    "theme.mix" = "MAJ+KVmdHDgu9MoL3EFZBlbHlxWkbXxMaK5d367R/Uw=";
    "thememd.mix" = "isTKHkjOjzTNHVz1s6YS3QRcl9Mg3P19EMDB55HcGcU=";
    "wdt.mix" = "sPulnIgpJf3pkl/pqC2JjTQodvba6yodcLYd+W0X//s=";
  };
  prepareAssets =
    assets
    |> lib.mapAttrsToList (filename: sha256: "fetch ${filename} ${sha256} &")
    |> lib.concatStringsSep "\n";
  launcher = writeShellScript "vera20k" ''
    set -o errexit
    set -o nounset
    set -o pipefail

    cleanup() {
      jobs -pr | xargs -r kill
      wait
    }
    trap cleanup EXIT INT TERM

    state="''${XDG_STATE_HOME:-$HOME/.local/state}/VERA20k"
    config="''${XDG_CONFIG_HOME:-$HOME/.config}/VERA20k"
    cache="''${XDG_CACHE_HOME:-$HOME/.cache}/VERA20k"
    assets=$cache/assets

    mkdir -p $assets
    cd $assets
    . $config/launcher

    download() {
      local filename=$1
      echo >&2 "Download $filename..."
      ${lib.getExe curl} --silent --aws-sigv4 "aws:amz:auto:s3" \
      --user "$R2_ACCESS_KEY_ID:$R2_SECRET_ACCESS_KEY" \
      "$R2_ENDPOINT/assets/$filename" \
      -o $filename
    }
    check() {
      local filename=$1
      local sha256=$2
      test $sha256 = $(cksum --algorithm=sha256 $filename --raw | base64)
    }
    fetch() {
      local filename=$1
      local sha256=$2

      if ! test -e $filename || ! check $filename $sha256; then
        download $filename
      fi

      if ! check $filename $sha256; then
        echo >&2 "check sum failed for $filename"
      fi
    }

    ${prepareAssets}
    wait

    mkdir -p $state
    cd $state

    cat > config.toml << toml
    [paths]
    ra2_dir = "$assets"
    toml

    RUST_LOG=''${RUST_LOG:-none} \
    LD_LIBRARY_PATH=${
      lib.makeLibraryPath [
        wayland
        libxkbcommon
        vulkan-loader
      ]
    } exec ${lib.getExe vera20k-unwrapped} "$@"
  '';
in
runCommand "vera20k" { } ''
  mkdir -p $out/bin
  cp ${launcher} $out/bin/vera20k

  desktop=$out/share/applications/VERA20k.desktop
  mkdir -p $(dirname $desktop)
  cp ${vera20k-unwrapped.src}/.github/release/linux/vera20k.desktop $desktop

  icon=$out/share/icons/hicolor/512x512/apps/vera20k.png
  mkdir -p $(dirname $icon)
  cp ${vera20k-unwrapped.src}/.github/release/icon.png $icon
''
