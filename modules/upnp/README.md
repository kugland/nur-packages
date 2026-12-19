# upnp

Options: `networking.upnp`

Forwards TCP and UDP ports on your router via UPnP, using `upnpc` from `miniupnpc`.

## Options

| Option                   | Default                                | Description                          |
| ------------------------ | -------------------------------------- | ------------------------------------ |
| `enable`                 | `true`                                 | Not used by the module at the moment; `forward.enable` controls everything. |
| `forward.enable`         | `true` if there are interfaces and ports | Turn on port forwarding.           |
| `forward.ifaces`         | `[ config.hostConfig.primaryNetIface ]` | Interfaces to forward ports on.     |
| `forward.tcpPorts`       | `[ ]`                                  | TCP ports to forward.                |
| `forward.udpPorts`       | `[ ]`                                  | UDP ports to forward.                |
| `forward.updateInterval` | `"15m"`                                | How often to refresh the mappings.   |

The default of `forward.ifaces` reads `config.hostConfig`, which is defined in my own
configuration. If you use this module, set it yourself.

## What it does

- Adds a template service, `upnpc@<iface>.service`. When the interface is up, it removes any
  existing mappings for the ports, then maps them again to this machine with `upnpc -r`. The
  service can only use that interface, and only `AF_INET` and `AF_NETLINK` sockets, so it works
  over IPv4 only.
- Adds a timer, `upnpc@<iface>.timer`, for each interface. It runs the service 1 minute after
  boot and then every `updateInterval`.
- Warns if forwarding is enabled with no ports or no interfaces.
- If `networking.nftables.enable` is set, adds rules to the `inet nixos-fw` table that let the
  router’s replies to SSDP discovery through the firewall. Each source port used for a discovery
  request to `239.255.255.250:1900` is remembered for 5 seconds, and UDP packets to that port are
  accepted. With the iptables-based firewall you have to allow these replies yourself.

## Usage

```nix
{
  imports = [ inputs.kugland.modules.nixos.upnp ];
  networking.upnp.forward = {
    ifaces = [ "eth0" ];
    tcpPorts = [ 22000 ];
    udpPorts = [ 22000 21027 ];
  };
}
```

Here `inputs.kugland` is this repository added as a flake input
(`kugland.url = "github:kugland/nur-packages";`).
