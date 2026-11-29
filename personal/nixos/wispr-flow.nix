{ lib, pkgs, ... }:

let
  pname = "wispr-flow";
  version = "1.6.1337-1.0.5";

  src = pkgs.fetchurl {
    url = "https://github.com/wispr-flow-linux/wispr-flow-linux/releases/download/v1.0.5%2Bwispr1.6.1337/wispr-flow-${version}-x86_64.AppImage";
    hash = "sha256-FJtxBgDtKdZSboiwm15tGBU5wXhBxykHp7qYJ1P9YyY=";
  };

  contents = pkgs.appimageTools.extractType2 {
    inherit pname version src;
  };

  wispr-flow = pkgs.appimageTools.wrapType2 {
    inherit pname version src;

    extraPkgs =
      pkgs: with pkgs; [
        wl-clipboard
        xclip
        xsel
      ];

    extraInstallCommands = ''
      install -Dm644 \
        ${contents}/ai.wisprflow.WisprFlow.desktop \
        $out/share/applications/ai.wisprflow.WisprFlow.desktop
      substituteInPlace $out/share/applications/ai.wisprflow.WisprFlow.desktop \
        --replace-fail "Exec=AppRun %U" "Exec=wispr-flow %U"

      cp -r ${contents}/usr/share/icons $out/share/
    '';

    meta = {
      description = "Wispr Flow voice dictation for Linux (unofficial port)";
      homepage = "https://github.com/wispr-flow-linux/wispr-flow-linux";
      license = lib.licenses.unfree;
      mainProgram = pname;
      platforms = [ "x86_64-linux" ];
    };
  };
in
{
  environment.systemPackages = [ wispr-flow ];

  # Wispr uses uinput for text injection and reads input events for its
  # push-to-talk shortcut. uaccess limits access to the active login session;
  # the input group is a fallback for compositors where that ACL is unavailable.
  boot.kernelModules = [ "uinput" ];
  services.udev.extraRules = ''
    KERNEL=="uinput", SUBSYSTEM=="misc", OPTIONS+="static_node=uinput", TAG+="uaccess", GROUP="input", MODE="0660"
    SUBSYSTEM=="input", KERNEL=="event*", TAG+="uaccess", GROUP="input", MODE="0660"
  '';
}
