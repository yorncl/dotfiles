# NixOS module: force-install Intent Gate in Firefox and close the side doors.
#
# Usage, in desktop.nix:
#   imports = [ ./intent-gate.nix ];
#   intentGate = {
#     enable = true;
#     xpi = ./intent-gate-0.2.0.xpi;   # signed build from `npm run sign`
#   };
#
# To undo, set enable = false and rebuild. That's deliberate: reversible,
# but not on impulse.
{ config, lib, ... }:
let
  cfg = config.intentGate;
  extId = "intent-gate@self";

  # Read by every Chromium-based browser at startup, however it was launched
  # (nix run, nix-shell, AppImage...). Applies in Incognito and Tor windows too.
  # Brave is only for Tor here, so the gated sites are blocked outright rather
  # than given the extension's softer rules. X keeps logged-out viewing, as in
  # Firefox: only its login and signup paths are blocked.
  chromiumPolicy = builtins.toJSON {
    URLBlocklist = [
      "youtube.com" "youtu.be" "youtube-nocookie.com"
      "twitch.tv"
      "discord.com" "discord.gg"
      "reddit.com" "redd.it"
      "news.ycombinator.com"
      "linkedin.com"
      "x.com/login" "x.com/i/flow" "x.com/signup" "x.com/home"
      "twitter.com/login" "twitter.com/i/flow" "twitter.com/signup" "twitter.com/home"
    ];
    # Keeps Chromium's own DoH from routing around the hosts block below.
    DnsOverHttpsMode = "off";
  };
in
{
  options.intentGate = {
    enable = lib.mkEnableOption "Intent Gate browser setup";

    xpi = lib.mkOption {
      type = lib.types.nullOr lib.types.path;
      default = null;
      description = "Signed Intent Gate .xpi. Release Firefox refuses unsigned extensions.";
    };

    blockChromium = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Block the gated sites (and X login) in Brave/Chromium/Chrome through managed policy.";
    };

    blockSystemDns = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = ''
        Make `dnsBlockDomains` unresolvable system-wide (yt-dlp, mpv, other
        browsers) through /etc/hosts. Firefox gets its own DNS over HTTPS so it
        can still reach them, through the extension.
      '';
    };

    dnsBlockDomains = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [
        "youtube.com" "www.youtube.com" "m.youtube.com" "youtu.be" "youtube-nocookie.com" "www.youtube-nocookie.com"
        "twitch.tv" "www.twitch.tv" "m.twitch.tv"
      ];
      description = "Hosts made unresolvable outside Firefox when blockSystemDns is on. /etc/hosts has no wildcards: list each host.";
    };
  };

  config = lib.mkIf cfg.enable (lib.mkMerge [
    (lib.mkIf (cfg.xpi != null) {
      programs.firefox.policies = {
        ExtensionSettings.${extId} = {
          installation_mode = "force_installed";
          install_url = "file://${cfg.xpi}";
          private_browsing = true;
        };
        # Troubleshoot Mode starts Firefox with every extension disabled.
        DisableSafeMode = true;
      };
    })

    (lib.mkIf cfg.blockChromium {
      environment.etc."brave/policies/managed/intent-gate.json".text = chromiumPolicy;
      environment.etc."chromium/policies/managed/intent-gate.json".text = chromiumPolicy;
      environment.etc."opt/chrome/policies/managed/intent-gate.json".text = chromiumPolicy;
    })

    (lib.mkIf cfg.blockSystemDns {
      networking.hosts."0.0.0.0" = cfg.dnsBlockDomains;
      networking.hosts."::" = cfg.dnsBlockDomains;

      programs.firefox.policies = {
        DNSOverHTTPS = {
          Enabled = true;
          # Matches the family-filter resolver you already use (1.1.1.3).
          ProviderURL = "https://family.cloudflare-dns.com/dns-query";
          # MagicDNS names have to keep going through resolved.
          ExcludedDomains = [ "ts.net" "localhost" ];
          Fallback = true;
          Locked = true;
        };
        Preferences = {
          # By default Firefox resolves anything listed in /etc/hosts natively
          # and skips DoH. Without this the hosts block would hit Firefox too.
          "network.trr.exclude-etc-hosts" = { Value = false; Status = "locked"; };
        };
      };
    })
  ]);
}
