# quickemu VMs (no NixOS module; package bundles qemu+smbd, swtpm, OVMF, spicy).
{ pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    quickemu
    # remote-viewer: `quickemu --viewer remote-viewer`
    virt-viewer
  ];

  # Pass host USB devices to guests via the SPICE viewer
  virtualisation.spiceUSBRedirection.enable = true;

  # macOS/Windows guests need unhandled MSRs ignored; replaces `quickemu --ignore-msrs-always`
  boot.extraModprobeConfig = "options kvm ignore_msrs=1 report_ignored_msrs=0";
}
