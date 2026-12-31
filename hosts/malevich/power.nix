# Power management for the ThinkPad T14s Gen 6 AMD (Ryzen AI 7 PRO 360).
# Goal: maximum battery life unplugged, full performance on AC, switched automatically.
#
# TLP profiles (TLP 1.10 setting suffixes):
#   performance  _AC   automatic on AC
#   balanced     _BAT  manual only (tlpctl, or a power menu via tlp-pd)
#   power-saver  _SAV  automatic on battery
# Settings without a _SAV variant in TLP 1.10 (RUNTIME_PM, AHCI_RUNTIME_PM,
# WIFI_PWR, SOUND_POWER_SAVE) use the _BAT value in power-saver.
{ config, ... }:
{
  services = {
    tlp = {
      enable = true;

      # tlp-pd provides the power-profiles-daemon D-Bus API
      pd.enable = true;

      settings = {
        # --- Profile selection ---
        TLP_PROFILE_AC = "PRF";
        TLP_PROFILE_BAT = "SAV";
        # 2 = smart: a profile picked by hand is kept until a plug/unplug would change it
        TLP_AUTO_SWITCH = 2;

        # --- Platform profile (amd-pmf + thinkpad-acpi) ---
        PLATFORM_PROFILE_ON_AC = "performance";
        PLATFORM_PROFILE_ON_BAT = "balanced";
        PLATFORM_PROFILE_ON_SAV = "low-power";

        # --- CPU (amd-pstate-epp, active mode) ---
        CPU_SCALING_GOVERNOR_ON_AC = "performance";
        CPU_SCALING_GOVERNOR_ON_BAT = "powersave";
        CPU_SCALING_GOVERNOR_ON_SAV = "powersave";

        # With the performance governor, amd-pstate-epp only allows EPP "performance".
        CPU_ENERGY_PERF_POLICY_ON_AC = "performance";
        CPU_ENERGY_PERF_POLICY_ON_BAT = "balance_power";
        CPU_ENERGY_PERF_POLICY_ON_SAV = "power";

        CPU_BOOST_ON_AC = 1;
        CPU_BOOST_ON_BAT = 1;
        CPU_BOOST_ON_SAV = 0;

        # --- Graphics (Radeon 880M) ---
        RADEON_DPM_PERF_LEVEL_ON_AC = "auto";
        RADEON_DPM_PERF_LEVEL_ON_BAT = "auto";
        RADEON_DPM_PERF_LEVEL_ON_SAV = "low";

        # Adaptive backlight management on the internal panel: 0 = off ... 4 = strongest
        AMDGPU_ABM_LEVEL_ON_AC = 0;
        AMDGPU_ABM_LEVEL_ON_BAT = 1;
        AMDGPU_ABM_LEVEL_ON_SAV = 3;

        # --- PCIe / runtime PM ---
        PCIE_ASPM_ON_AC = "default";
        PCIE_ASPM_ON_BAT = "default";
        PCIE_ASPM_ON_SAV = "powersupersave";

        # RUNTIME_PM_DRIVER_DENYLIST = (amdgpu mei_me nouveau nvidia xhci_hcd)
        RUNTIME_PM_ON_AC = "on";
        RUNTIME_PM_ON_BAT = "auto";

        # --- Storage (NVMe is covered by AHCI_RUNTIME_PM) ---
        DISK_DEVICES = "nvme0n1";
        AHCI_RUNTIME_PM_ON_AC = "on";
        AHCI_RUNTIME_PM_ON_BAT = "auto";

        # --- Wi-Fi (Qualcomm WCN785x, ath12k) ---
        # If power save causes drops away from AC, set WIFI_PWR_ON_BAT = "off".
        WIFI_PWR_ON_AC = "off";
        WIFI_PWR_ON_BAT = "on";

        # --- Audio ---
        SOUND_POWER_SAVE_ON_AC = 0;
        SOUND_POWER_SAVE_ON_BAT = 1;

        # --- USB ---
        # Input (usbhid), audio (RME Babyface) and printers are excluded by TLP's defaults.
        # Add misbehaving devices to USB_DENYLIST as "vendor:product".
        USB_AUTOSUSPEND = 1;

        # --- Battery care (thinkpad_acpi) ---
        # `sudo tlp fullcharge` charges to 100% once; the limits come back on unplug.
        START_CHARGE_THRESH_BAT0 = 75;
        STOP_CHARGE_THRESH_BAT0 = 80;
        RESTORE_THRESHOLDS_ON_BAT = 1;
      };
    };

    # can't run alongside TLP (tlp-pd replaces its API).
    power-profiles-daemon.enable = false;

    # The NixOS tlp module doesn't register tlp-pd's D-Bus policy, without which the
    # service can't claim its bus names (net.hadess.PowerProfiles and
    # org.freedesktop.UPower.PowerProfiles).
    dbus.packages = [ config.services.tlp.pd.package ];

    # Low battery: poweralertd notifies (home services.nix); HybridSleep at the action level
    upower = {
      enable = true;
      percentageLow = 15;
      percentageCritical = 7;
      percentageAction = 4;
      criticalPowerAction = "HybridSleep";
    };

    # Lid: suspend only on battery with no external display; otherwise dwl just
    # turns the built-in screen off (lid patch, home/<user>/desktop/dwl).
    logind.settings.Login = {
      HandleLidSwitch = "suspend-then-hibernate";
      HandleLidSwitchExternalPower = "ignore";
      HandleLidSwitchDocked = "ignore";
    };
  };

  # `power auto` / `power full` from menusys, which has no terminal for a password
  security.sudo.extraRules = [
    {
      users = [ "toby" ];
      commands =
        map
          (command: {
            inherit command;
            options = [ "NOPASSWD" ];
          })
          [
            "/run/current-system/sw/bin/tlp start"
            "/run/current-system/sw/bin/tlp fullcharge BAT0"
          ];
    }
  ];

  # Bluetooth adapter off at boot
  hardware.bluetooth.powerOnBoot = false;

  # Suspends use suspend-then-hibernate: no HibernateDelaySec, so it hibernates below 5%
  # Hibernate: resume from the LUKS swap (unlocked in the initrd, see default.nix)
  boot.resumeDevice = "/dev/mapper/luks-8b30b94a-38dc-4b23-be00-391322a59fd4";
}
