# bindMounts

Options: `systemd.bindMounts`

Declares bind mounts as systemd mount units from a simple attribute set.

## Options

`systemd.bindMounts` (default `{ }`) maps each mount point to the directory to mount there. An entry
is either that directory, as a string, or a set with these options:

- `what`: directory to mount.
- `options` (default `[ ]`): mount options, such as `ro`, besides `bind`.
- `unit` (default `{ }`): settings for the mount unit, as in an entry of `systemd.mounts`. Lists add
  to what this module sets, except `wantedBy`, which replaces it. With `wantedBy = [ ]`, the mount is
  only started by the units that need it.

Each entry becomes a `systemd.mounts` unit, wanted by `multi-user.target`. systemd names the unit
after the mount point, so `/var/lib/docker` becomes `var-lib-docker.mount`.

## Usage

```nix
{
  imports = [ inputs.kugland.modules.nixos.bindMounts ];
  systemd.bindMounts = {
    "/var/lib/docker" = "/mnt/docker";
    "/srv/media" = {
      what = "/home/alice/Media";
      options = [ "ro" "nosuid" ];
      # Mounted and unmounted along with the service.
      unit = {
        wantedBy = [ ];
        requiredBy = [ "my-server.service" ];
        before = [ "my-server.service" ];
        partOf = [ "my-server.service" ];
      };
    };
  };
}
```

Here `inputs.kugland` is this repository added as a flake input
(`kugland.url = "github:kugland/nur-packages";`).
