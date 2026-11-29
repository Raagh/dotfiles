{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:

let
  certutil = lib.getExe' pkgs.nss.tools "certutil";
  autofirmaDir = "${config.home.homeDirectory}/.afirma/Autofirma";
  nssDb = "${config.home.homeDirectory}/.pki/nssdb";
in
{
  imports = [
    inputs.autofirma-nix.homeManagerModules.autofirma
    inputs.autofirma-nix.homeManagerModules.configuradorfnmt
  ];

  programs.autofirma.enable = true;
  programs.configuradorfnmt.enable = true;

  home.activation.installAutofirmaChromeCert = lib.hm.dag.entryAfter [ "createAutoFirmaCert" ] ''
    run mkdir -p "${nssDb}"

    if [[ ! -f "${nssDb}/cert9.db" ]]; then
      run ${certutil} -N --empty-password -d "sql:${nssDb}"
    fi

    ${certutil} -D -d "sql:${nssDb}" -n "AutoFirma ROOT" 2>/dev/null || true
    run ${certutil} -A -d "sql:${nssDb}" -n "AutoFirma ROOT" -t "C,," \
      -i "${autofirmaDir}/Autofirma_ROOT.cer"
  '';

  xdg.mimeApps.defaultApplications = {
    "x-scheme-handler/afirma" = [ "Autofirma.desktop" ];
    "x-scheme-handler/fnmtcr" = [ "configuradorfnmt.desktop" ];
  };
}
