# nur-packages

**My personal [NUR](https://github.com/nix-community/NUR) repository**

![Build and populate cache](https://github.com/kugland/nur-packages/workflows/Build%20and%20populate%20cache/badge.svg)
[![Cachix Cache](https://img.shields.io/badge/cachix-kugland-blue.svg)](https://kugland.cachix.org)

# Packages

- [auditok](./pkgs/auditok/): An audio/acoustic activity detection and audio segmentation tool.
- [bip39](./pkgs/bip39/): Generate BIP-0039 mnemonic phrases. **(Written by me)**
- [bop](./pkgs/bop/): Friendly modules for Pure Data vanilla, suited to embedded, distributed and
  miscellaneous digital musical applications.
- [cursor](./pkgs/cursor/): AI-first code editor built on VS Code (unfree).
- [ffsubsync](./pkgs/ffsubsync/): Automagically synchronize subtitles with video.
- [musescore](./pkgs/musescore/): Free and open-source music notation software for creating,
  playing and printing sheet music (packaged from the upstream AppImage).
- [my-bookmarks-pl](./pkgs/my-bookmarks-pl/): Simple script to manage bookmarks in a text file and
  display them using rofi. **(Written by me)**
- [neocities-deploy](./pkgs/neocities-deploy/): CLI tool for deploying your Neocities site.
  **(Written by me)**
- [pd-else](./pkgs/pd-else/): EL Locus Solus' Externals for Pure Data.
- [pd-midifile](./pkgs/pd-midifile/): Read and write MIDI files (.mid) with Pd.
- [pd-vstplugin](./pkgs/pd-vstplugin/): Pd external to load VST2 and VST3 plugins.
- [puredata](./pkgs/puredata/): Real-time graphical programming environment for audio, video and
  graphical processing. Also provides `puredata-with-plugins`, a function that wraps Pd with a
  list of plugins (e.g. `puredata-with-plugins [ pd-else pd-midifile ]`).
- [pysubs2](./pkgs/pysubs2/): A Python library for editing subtitle files.

# Modules

## google-authenticator-singlesecret

**I’m not a security expert, so use this at your own risk.**

[**google-authenticator-singlesecret**](./modules/google-authenticator-singlesecret/) is a
module that overlays a patched version of `google-authenticator-libpam` that hardcodes the options
`secret`, `user` and `echo_verification_code` as a workaround to the NixOS module `security.pam`
inability to pass arbitrary options to the Google Authenticator PAM module.

With the original configuration, you can only use secrets stored at your own home directory and
readable by your own user, making it useless for `sudo` (the secret is readable by your user
*before* you acquire privileges). In this version, the secret is readable only by a single user
(default: `totp-auth`), and resides at this user’s home directory (default: `/var/lib/totp-auth`).

This setup only makes sense on a single-user system.

To use this module, add the following to your `configuration.nix`:

```nix
{
  imports = [ pkgs.nur.repos.kugland.modules.google-authenticator-singlesecret ];
  security.pam.services.google-authenticator = {
    enable = true;
    #user = "totp-auth"; # Change the user name if you want
    #secret-dir = "/var/lib/totp-auth"; # Change the secret directory if you want
    echo = true; # If you want the verification code to be echoed to the terminal, I like it.
  };
  security = {
    sudo = {
      enable = true;
      # For some reason, with this config sudo lectures us every time, let's suppress it.
      extraConfig = ''Defaults lecture="never"'';
    };
    pam.services = {
      # Now enable Google Authenticator for su and sudo :-)
      su.googleAuthenticator.enable = true; # enable 2FA for su
      sudo.googleAuthenticator.enable = true; # enable 2FA for sudo
    };
  };
}
```

After adding this and rebuilding your system, you **MUST** run `setup-google-authenticator-singlesecret.sh`
as root to configure the secret for the user you specified. If you don’t, you will not be able
to easily `sudo` again.

# Overlays

*Sorry, no overlays yet.*

# License

All the Nix expressions in this repository are licensed under the [MIT license](./LICENSE).
The packages themselves are licensed under the licenses specified by their respective authors.
