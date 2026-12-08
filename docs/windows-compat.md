# Windows-compatible command line

> Language: English | [繁體中文（臺灣）](windows-compat.zh-TW.md)

`aether-wintools` is an `included` package on the installation DVD. It provides
the `win` front end, which maps familiar Microsoft Windows command-line verbs to
the closest Linux tools.

## Install and run

Mount the installed OS from the recovery console (option 2), then:

```sh
installer.sh install aether-wintools
```

Inside the installed OS:

```sh
win help
win list
win ipconfig
win ipconfig /all
win tasklist
win taskkill /PID 1234 /F
win nslookup example.org
win shutdown /r
```

`win` is a translation layer, not a Windows emulator. When a backing tool is
missing it prints the missing command and exits with status 127 instead of
silently doing nothing.

## Command map

| Windows | `win` command | Linux implementation |
| --- | --- | --- |
| `ipconfig` | `win ipconfig [/all]` | `ip -brief addr` / `ip addr` |
| `route print` | `win route` | `ip route` |
| `netstat` | `win netstat` | `ss -tulpn` |
| `arp -a` | `win arp` | `ip neigh` |
| `nslookup` | `win nslookup HOST` | `dig +short`, `getent hosts` |
| `ping` | `win ping [-n COUNT] HOST` | `ping -c` |
| `tracert` | `win tracert HOST` | `traceroute`, `tracepath` |
| `pathping` | `win pathping HOST` | `mtr -r -c 10` |
| `tasklist` | `win tasklist` | `ps -eo pid,user,pcpu,pmem,comm` |
| `taskkill` | `win taskkill /PID N [/F]` | `kill -TERM` / `-KILL` |
| `services.msc` | `win services` | `systemctl list-units --type=service` |
| `sc query` | `win sc query NAME` | `systemctl status` |
| `eventvwr` | `win eventvwr` | `journalctl -xe` |
| `wevtutil` | `win wevtutil [N]` | `journalctl -n` |
| `systeminfo` | `win systeminfo` | `uname`, `lscpu`, `/proc/meminfo` |
| `whoami` | `win whoami` | `id -un` |
| `ver` / `winver` | `win ver`, `win winver` | `uname -r`, `/etc/os-release` |
| `dir` | `win dir [PATH]` | `ls -la` |
| `copy` / `xcopy` | `win copy SRC DST` | `cp -a` |
| `move` | `win move SRC DST` | `mv` |
| `del` | `win del FILE...` | `rm -i` |
| `type` | `win type FILE...` | `cat` |
| `more` | `win more FILE...` | `less` |
| `findstr` | `win findstr PATTERN` | `grep -n` |
| `where` | `win where CMD` | `command -v` |
| `cls` | `win cls` | `clear` |
| `shutdown /r`, `/s`, `/h` | `win shutdown /r` | `systemctl reboot` / `poweroff` / `halt` |
| `runas` | `win runas CMD` | `sudo`, `pkexec` |
| `diskpart` | `win diskpart` | `lsblk -f`, `fdisk -l` |
| `chkdsk` | `win chkdsk DEVICE` | `fsck -f` |
| `format` | `win format DEVICE` | `mkfs.ext4` |
| `vol` | `win vol [DEVICE]` | `blkid`, `lsblk -f` |
| `mountvol` | `win mountvol ...` | `mount` |
| `attrib` | `win attrib FILE` | `lsattr` |
| `icacls` | `win icacls PATH` | `getfacl` |
| `takeown` | `win takeown USER FILE` | `chown` |
| `driverquery` / `devmgmt.msc` | `win driverquery` | `lspci -k`, `lsusb -t`, `lsmod` |
| `wmic` | `win wmic` | `dmidecode`, `lshw` |
| `msinfo32` | `win msinfo32` | `inxi -F` |
| `perfmon` | `win perfmon` | `vmstat`, `sar` |
| `resmon` / `taskmgr` | `win taskmgr` | `plasma-systemmonitor`, `htop`, `top` |
| `cleanmgr` | `win cleanmgr [PATH]` | `du -sh`, `journalctl --vacuum-size` |
| `defrag` | `win defrag` | `fstrim -av` |
| `bcdedit` | `win bcdedit` | `efibootmgr -v` |
| `bootrec` | `win bootrec` | `efibootmgr`, `grub-install` |
| `powercfg` | `win powercfg` | `upower -d`, sysfs power supply |
| `netsh wlan` | `win netsh wlan` | `nmcli dev wifi` |
| `netsh advfirewall` | `win netsh advfirewall` | `ufw status`, `nft list ruleset` |
| `net use` | `win net use UNC MOUNTPOINT` | `mount -t cifs` |
| `net user` | `win net user [NAME]` | `passwd` |
| `net localgroup` | `win net localgroup ...` | `groupadd`, `gpasswd` |
| `schtasks` | `win schtasks` | `crontab -l`, `systemctl list-timers` |
| `at` | `win at ...` | `at` |
| `klist` | `win klist` | `klist` |
| `gpupdate` / `gpresult` | `win gpupdate` | `realmd`, `sssd` guidance |
| `auditpol` | `win auditpol` | `auditctl -l` |
| `certmgr` | `win certmgr` | `p11-kit list-modules`, `trust list` |
| `cipher` | `win cipher` | `cryptsetup` guidance |
| `robocopy` | `win robocopy SRC DST` | `rsync -a --info=progress2` |
| `comp` / `compact` | `win comp FILE` | `gzip -k`, `xz -k` |
| `expand` | `win expand FILE` | `cabextract` |
| `fc` | `win fc A B` | `diff -u` |
| `clip` | `win clip` | `wl-copy`, `xclip` |
| `calc` | `win calc` | `qalc`, `bc -l` |
| `notepad` | `win notepad [FILE]` | `kate`, `vi` |
| `explorer` | `win explorer [PATH]` | `dolphin` |
| `control` | `win control` | `systemsettings` |
| `mstsc` | `win mstsc` | `remmina`, `xfreerdp` |

## Scope and limits

- Commands are translated, not emulated: no registry, WMI, COM, Active
  Directory or Windows driver model.
- Administrative commands (`diskpart`, `chkdsk`, `format`, `wmic`, `defrag`,
  `bcdedit`) need root and operate on real devices; `win` does not add safety
  checks beyond the underlying tool.
- `win` uses whatever implementation is installed. For example, `win netstat`
  uses `ss` when `iproute2` is present and falls back to `netstat`.
- Group Policy and MDM policy are not reproduced; `win gpupdate` points at
  `realmd`/`sssd`, and endpoint policy is handled by `aether-mdm`.

## Package contents

```
/usr/bin/win
/usr/share/aether/wintools/README
```
