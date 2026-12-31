# Boots a VM and uses the mounts. Whether systemd orders them well, and mount
# takes their options, only shows when they are started.
{ pkgs }:
{
  bind-mounts = pkgs.testers.runNixOSTest {
    name = "bind-mounts";
    globalTimeout = 5 * 60;

    nodes.machine =
      { utils, ... }:
      let
        mountUnits = map (where: "${utils.escapeSystemdPath where}.mount") [
          "/srv/plain"
          "/srv/tied"
        ];
      in
      {
        imports = [ ../. ];

        systemd.bindMounts = {
          "/srv/plain" = "/srv/source/plain";
          "/srv/tied" = {
            what = "/srv/source/plain";
            options = [ "ro" ];
            unit = {
              wantedBy = [ ];
              requiredBy = [ "consumer.service" ];
              before = [ "consumer.service" ];
              partOf = [ "consumer.service" ];
            };
          };
        };

        systemd.services = {
          # The mounts need their sources before systemd-tmpfiles runs.
          sources = {
            unitConfig.DefaultDependencies = false;
            after = [ "systemd-sysusers.service" ];
            before = mountUnits;
            requiredBy = mountUnits;
            serviceConfig = {
              Type = "oneshot";
              RemainAfterExit = true;
            };
            script = ''
              mkdir -p /srv/source/plain
              touch /srv/source/plain/file
            '';
          };

          consumer = {
            serviceConfig = {
              Type = "oneshot";
              RemainAfterExit = true;
            };
            script = "test -e /srv/tied/file";
          };
        };
      };

    testScript = ''
      machine.wait_for_unit("multi-user.target")

      with subtest("A plain string is a writable bind mount"):
          machine.succeed(
              "mountpoint /srv/plain",
              "touch /srv/plain/new",
              "test -e /srv/source/plain/new",
          )

      with subtest("Unit settings tie a mount to a service"):
          machine.fail("mountpoint /srv/tied")
          machine.succeed("systemctl start consumer.service", "mountpoint /srv/tied")
          machine.fail("touch /srv/tied/new2")
          machine.succeed("systemctl stop consumer.service")
          machine.wait_until_fails("mountpoint /srv/tied")
    '';
  };
}
