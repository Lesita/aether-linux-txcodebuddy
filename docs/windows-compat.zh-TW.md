# Windows 相容命令列

> 語言：[English](windows-compat.md) | 繁體中文（臺灣，國語）

`aether-wintools` 是安裝 DVD 上的 `included` 套件，提供 `win` 前端，
把熟悉的 Microsoft Windows 命令列動詞對應到最接近的 Linux 工具。

## 安裝與執行

從救援主控台掛載已安裝的作業系統（選項 2），然後執行：

```sh
installer.sh install aether-wintools
```

進入已安裝的作業系統後：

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

`win` 是翻譯層，不是 Windows 模擬器。若缺少對應的底層工具，它會印出缺少的
指令並以狀態碼 127 結束，不會默默什麼都不做。

## 命令對照表

| Windows | `win` 指令 | Linux 實作 |
| --- | --- | --- |
| `ipconfig` | `win ipconfig [/all]` | `ip -brief addr`／`ip addr` |
| `route print` | `win route` | `ip route` |
| `netstat` | `win netstat` | `ss -tulpn` |
| `arp -a` | `win arp` | `ip neigh` |
| `nslookup` | `win nslookup HOST` | `dig +short`、`getent hosts` |
| `ping` | `win ping [-n COUNT] HOST` | `ping -c` |
| `tracert` | `win tracert HOST` | `traceroute`、`tracepath` |
| `pathping` | `win pathping HOST` | `mtr -r -c 10` |
| `tasklist` | `win tasklist` | `ps -eo pid,user,pcpu,pmem,comm` |
| `taskkill` | `win taskkill /PID N [/F]` | `kill -TERM`／`-KILL` |
| `services.msc` | `win services` | `systemctl list-units --type=service` |
| `sc query` | `win sc query NAME` | `systemctl status` |
| `eventvwr` | `win eventvwr` | `journalctl -xe` |
| `wevtutil` | `win wevtutil [N]` | `journalctl -n` |
| `systeminfo` | `win systeminfo` | `uname`、`lscpu`、`/proc/meminfo` |
| `whoami` | `win whoami` | `id -un` |
| `ver`／`winver` | `win ver`、`win winver` | `uname -r`、`/etc/os-release` |
| `dir` | `win dir [PATH]` | `ls -la` |
| `copy`／`xcopy` | `win copy SRC DST` | `cp -a` |
| `move` | `win move SRC DST` | `mv` |
| `del` | `win del FILE...` | `rm -i` |
| `type` | `win type FILE...` | `cat` |
| `more` | `win more FILE...` | `less` |
| `findstr` | `win findstr PATTERN` | `grep -n` |
| `where` | `win where CMD` | `command -v` |
| `cls` | `win cls` | `clear` |
| `shutdown /r`、`/s`、`/h` | `win shutdown /r` | `systemctl reboot`／`poweroff`／`halt` |
| `runas` | `win runas CMD` | `sudo`、`pkexec` |
| `diskpart` | `win diskpart` | `lsblk -f`、`fdisk -l` |
| `chkdsk` | `win chkdsk DEVICE` | `fsck -f` |
| `format` | `win format DEVICE` | `mkfs.ext4` |
| `vol` | `win vol [DEVICE]` | `blkid`、`lsblk -f` |
| `mountvol` | `win mountvol ...` | `mount` |
| `attrib` | `win attrib FILE` | `lsattr` |
| `icacls` | `win icacls PATH` | `getfacl` |
| `takeown` | `win takeown USER FILE` | `chown` |
| `driverquery`／`devmgmt.msc` | `win driverquery` | `lspci -k`、`lsusb -t`、`lsmod` |
| `wmic` | `win wmic` | `dmidecode`、`lshw` |
| `msinfo32` | `win msinfo32` | `inxi -F` |
| `perfmon` | `win perfmon` | `vmstat`、`sar` |
| `resmon`／`taskmgr` | `win taskmgr` | `plasma-systemmonitor`、`htop`、`top` |
| `cleanmgr` | `win cleanmgr [PATH]` | `du -sh`、`journalctl --vacuum-size` |
| `defrag` | `win defrag` | `fstrim -av` |
| `bcdedit` | `win bcdedit` | `efibootmgr -v` |
| `bootrec` | `win bootrec` | `efibootmgr`、`grub-install` |
| `powercfg` | `win powercfg` | `upower -d`、sysfs 電源資訊 |
| `netsh wlan` | `win netsh wlan` | `nmcli dev wifi` |
| `netsh advfirewall` | `win netsh advfirewall` | `ufw status`、`nft list ruleset` |
| `net use` | `win net use UNC MOUNTPOINT` | `mount -t cifs` |
| `net user` | `win net user [NAME]` | `passwd` |
| `net localgroup` | `win net localgroup ...` | `groupadd`、`gpasswd` |
| `schtasks` | `win schtasks` | `crontab -l`、`systemctl list-timers` |
| `at` | `win at ...` | `at` |
| `klist` | `win klist` | `klist` |
| `gpupdate`／`gpresult` | `win gpupdate` | `realmd`、`sssd` 操作指引 |
| `auditpol` | `win auditpol` | `auditctl -l` |
| `certmgr` | `win certmgr` | `p11-kit list-modules`、`trust list` |
| `cipher` | `win cipher` | `cryptsetup` 操作指引 |
| `robocopy` | `win robocopy SRC DST` | `rsync -a --info=progress2` |
| `comp`／`compact` | `win comp FILE` | `gzip -k`、`xz -k` |
| `expand` | `win expand FILE` | `cabextract` |
| `fc` | `win fc A B` | `diff -u` |
| `clip` | `win clip` | `wl-copy`、`xclip` |
| `calc` | `win calc` | `qalc`、`bc -l` |
| `notepad` | `win notepad [FILE]` | `kate`、`vi` |
| `explorer` | `win explorer [PATH]` | `dolphin` |
| `control` | `win control` | `systemsettings` |
| `mstsc` | `win mstsc` | `remmina`、`xfreerdp` |

## 範圍與限制

- 這些指令是翻譯而非模擬：沒有登錄檔、WMI、COM、Active Directory 或
  Windows 驅動程式模型。
- 系統管理指令（`diskpart`、`chkdsk`、`format`、`wmic`、`defrag`、
  `bcdedit`）需要 root，且會操作真實裝置；`win` 除了底層工具本身的檢查
  之外，不會額外增加安全防護。
- `win` 會使用系統上已安裝的實作。例如有 `iproute2` 時 `win netstat`
  使用 `ss`，否則退回 `netstat`。
- 群組原則與 MDM 原則不會被重現；`win gpupdate` 會指向
  `realmd`／`sssd`，端點原則則由 `aether-mdm` 負責。

## 套件內容

```
/usr/bin/win
/usr/share/aether/wintools/README
```
