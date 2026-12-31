{
  lib,
  config,
  ...
}:
let
  cfg = config.systemd.bindMounts;

  entry = lib.types.submodule {
    options = {
      what = lib.mkOption {
        type = lib.types.str;
        example = "/mnt/docker";
        description = "Directory to mount.";
      };
      options = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [ ];
        example = [
          "ro"
          "nosuid"
        ];
        description = "Mount options, besides `bind`.";
      };
      unit = lib.mkOption {
        type = lib.types.attrsOf lib.types.anything;
        default = { };
        example = {
          partOf = [ "my-server.service" ];
        };
        description = ''
          Settings for the mount unit, as in an entry of {option}`systemd.mounts`. Lists add to
          what this module sets, except `wantedBy`, which replaces it.
        '';
      };
    };
  };
in
{
  options.systemd.bindMounts = lib.mkOption {
    type = lib.types.attrsOf (lib.types.coercedTo lib.types.str (what: { inherit what; }) entry);
    default = { };
    example = {
      "/var/lib/docker" = "/mnt/docker";
      "/srv/media" = {
        what = "/home/alice/Media";
        options = [ "ro" ];
      };
    };
    description = "Bind mounts, by mount point. A string is short for an entry with only `what`.";
  };

  config.systemd.mounts = lib.mapAttrsToList (
    where: mount:
    lib.mkMerge [
      {
        inherit where;
        inherit (mount) what;
        # Defaults, so that `unit` can replace them: its type would drop a mkForce.
        description = lib.mkDefault "Bind mount ${mount.what} to ${where}";
        wantedBy = lib.mkDefault [ "multi-user.target" ];
        options = lib.concatStringsSep "," ([ "bind" ] ++ mount.options);
      }
      mount.unit
    ]
  ) cfg;
}
