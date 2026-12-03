{
  lib,
  pkgs,
  config,
  ...
}:
let
  cfg = config.programs.desktop.sddm;
  cursor = config.theme.cursor;
  isWayland = config.core.host.isWayland;

  # Astronaut doesn't request a cursor on its root view under Qt 6/Wayland.
  # https://github.com/Keyitdev/sddm-astronaut-theme/issues/93
  astronautWayland = pkgs.runCommandLocal "sddm-astronaut-wayland" { } ''
    mkdir -p "$out"
    cp -R --no-preserve=mode "${pkgs.sddm-astronaut}/share" "$out/"
    substituteInPlace "$out/share/sddm/themes/sddm-astronaut-theme/Main.qml" \
      --replace-fail '    id: root' '    id: root

        HoverHandler {
            cursorShape: Qt.ArrowCursor
        }'
  '';
in
{
  config = lib.mkIf cfg.enable {
    environment.systemPackages = [
      (if isWayland then astronautWayland else pkgs.sddm-astronaut)
    ];

    services.displayManager.sddm = {
      enable = true;
      wayland.enable = isWayland;
      theme = "sddm-astronaut-theme";
      package = pkgs.kdePackages.sddm;
      settings = lib.mkMerge [
        { Theme.Current = "sddm-astronaut-theme"; }
        (lib.mkIf (isWayland && cursor.enable) {
          # The Wayland greeter does not inherit the user's cursor search path.
          General.GreeterEnvironment = "XCURSOR_PATH=${cursor.package}/share/icons";
          Theme = {
            CursorTheme = cursor.name;
            CursorSize = cursor.size;
          };
        })
      ];
      extraPackages = with pkgs.kdePackages; [
        qtmultimedia
        qtsvg
        qtvirtualkeyboard
        qt5compat
      ];
    };
  };
}
