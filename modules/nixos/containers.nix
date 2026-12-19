# Rootless podman, the engine behind distrobox (see docs/distrobox.md)
_: {
  virtualisation.podman = {
    enable = true;
    # `docker` command for scripts that expect it
    dockerCompat = true;
    # Containers on one network reach each other by name (compose)
    defaultNetwork.settings.dns_enabled = true;
  };
}
