{ config, ... }:
{
  sops.templates."VERA20k/launcher" = {
    content =
      let
        ph = config.sops.placeholder;
      in
      ''
        R2_ACCESS_KEY_ID=${ph."r2/access_key_id"}
        R2_SECRET_ACCESS_KEY=${ph."r2/secret_access_key"}
        R2_ENDPOINT=https://${ph."r2/account_id"}.r2.cloudflarestorage.com
      '';
    path = "${config.xdg.configHome}/VERA20k/launcher";
  };
}
