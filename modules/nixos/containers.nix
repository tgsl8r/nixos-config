# Rootless podman, the engine behind distrobox (see docs/distrobox.md)
{ pkgs, ... }:
{
  virtualisation.podman = {
    enable = true;
    # `docker` command for scripts that expect it
    dockerCompat = true;
    # Containers on one network reach each other by name (compose)
    defaultNetwork.settings.dns_enabled = true;
  };

  # Provider for `podman compose` / `docker compose`
  environment.systemPackages = [ pkgs.podman-compose ];
}
