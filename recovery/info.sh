#!/bin/sh
# Architecture design: Li Ao <opensource@s.aoo.bike>
# System information reports for the Aether Linux recovery console.
# Usage: info.sh <all|cpu|memory|pci|usb|i2c|block|network|firmware|interrupts|kernel>

. /recovery/lib.sh

report_cpu() {
    section "CPU"
    _model=$(awk -F: '/model name/ {sub(/^[[:space:]]+/, "", $2); print $2; exit}' /proc/cpuinfo 2>/dev/null)
    [ -n "$_model" ] || _model=$(awk -F: '/Hardware/ {sub(/^[[:space:]]+/, "", $2); print $2; exit}' /proc/cpuinfo 2>/dev/null)
    printf '  model:        %s\n' "${_model:-unknown}"
    printf '  processors:   %s\n' "$(grep -c '^processor' /proc/cpuinfo 2>/dev/null)"
    printf '  architecture: %s\n' "$(uname -m 2>/dev/null)"
    _flags=$(grep -m 1 '^flags' /proc/cpuinfo 2>/dev/null | cut -d: -f2)
    [ -n "$_flags" ] && printf '  features:     %s\n' "$_flags" | head -c 200 && printf '\n'
}

report_memory() {
    section "Memory"
    awk '/^(MemTotal|MemFree|MemAvailable|Buffers|Cached|SwapTotal|SwapFree):/ {
        printf "  %-16s %10s %s\n", $1, $2, $3
    }' /proc/meminfo 2>/dev/null
    if have free; then
        printf '\n'
        free 2>/dev/null
    fi
}

report_pci() {
    section "PCI devices"
    if [ -d /sys/bus/pci/devices ]; then
        for _dev in /sys/bus/pci/devices/*; do
            [ -d "$_dev" ] || continue
            _vendor=$(head -n 1 "$_dev/vendor" 2>/dev/null)
            _device=$(head -n 1 "$_dev/device" 2>/dev/null)
            _class=$(head -n 1 "$_dev/class" 2>/dev/null)
            printf '  %-12s vendor=%s device=%s class=%s\n' \
                "${_dev##*/}" "${_vendor:-?}" "${_device:-?}" "${_class:-?}"
        done
    else
        printf '  PCI sysfs not present (CONFIG_PCI may be disabled)\n'
    fi
}

report_usb() {
    section "USB devices"
    if [ -d /sys/bus/usb/devices ]; then
        for _dev in /sys/bus/usb/devices/*; do
            [ -d "$_dev" ] || continue
            _idv=$(head -n 1 "$_dev/idVendor" 2>/dev/null)
            _idp=$(head -n 1 "$_dev/idProduct" 2>/dev/null)
            _prod=$(head -n 1 "$_dev/product" 2>/dev/null)
            _man=$(head -n 1 "$_dev/manufacturer" 2>/dev/null)
            printf '  %-14s id=%s:%s product=%s manufacturer=%s\n' \
                "${_dev##*/}" "${_idv:-?}" "${_idp:-?}" "${_prod:-?}" "${_man:-?}"
        done
    else
        printf '  USB sysfs not present\n'
    fi
}

report_i2c() {
    section "I2C adapters and devices"
    if [ -d /sys/bus/i2c/devices ]; then
        list_bus_attr /sys/bus/i2c/devices name
    else
        printf '  No I2C bus registered (enable CONFIG_I2C in the kernel)\n'
    fi
    for _node in /dev/i2c-*; do
        [ -e "$_node" ] && printf '  device node: %s\n' "$_node"
    done
}

report_block() {
    section "Block devices"
    for _disk in /sys/block/*; do
        [ -d "$_disk" ] || continue
        _sectors=$(head -n 1 "$_disk/size" 2>/dev/null)
        _mib="unknown"
        [ -n "$_sectors" ] && _mib=$((_sectors / 2048))
        printf '  %-12s %s MiB\n' "${_disk##*/}" "$_mib"
        for _part in "$_disk"/*; do
            case "${_part##*/}" in
                "${_disk##*/}"*|[0-9]*) [ -f "$_part/partition" ] && printf '      partition %s\n' "${_part##*/}" ;;
            esac
        done
    done
    if have fdisk; then
        printf '\n'
        fdisk -l 2>/dev/null | head -40
    fi
}

report_network() {
    section "Network interfaces"
    for _nic in /sys/class/net/*; do
        [ -d "$_nic" ] || continue
        _addr=$(head -n 1 "$_nic/address" 2>/dev/null)
        printf '  %-12s MAC=%s\n' "${_nic##*/}" "${_addr:-none}"
    done
    if have ifconfig; then
        printf '\n'
        ifconfig -a 2>/dev/null | head -40
    fi
}

report_firmware() {
    section "Firmware and board"
    if [ -d /sys/firmware/efi ]; then
        sysfs_value "UEFI bits" /sys/firmware/efi/fw_platform_size
    else
        printf '  UEFI:        not booted in UEFI mode\n'
    fi
    for _key in sys_vendor product_name product_version board_name bios_version; do
        sysfs_value "$_key" "/sys/class/dmi/id/$_key"
    done
    sysfs_value "kernel" /proc/version
}

report_interrupts() {
    section "Interrupts and modules"
    head -20 /proc/interrupts 2>/dev/null || printf '  /proc/interrupts unavailable\n'
    if have lsmod; then
        printf '\n'
        lsmod 2>/dev/null | head -30
    else
        printf '\n  (lsmod unavailable in this initramfs)\n'
    fi
}

report_kernel() {
    section "Kernel and uptime"
    uname -a 2>/dev/null
    printf '  uptime: '
    cat /proc/uptime 2>/dev/null
    printf '\n'
    section "Recent kernel messages"
    dmesg 2>/dev/null | tail -20 || printf '  dmesg unavailable\n'
}

case "${1:-all}" in
    cpu)        report_cpu ;;
    memory)     report_memory ;;
    pci)        report_pci ;;
    usb)        report_usb ;;
    i2c)        report_i2c ;;
    block)      report_block ;;
    network)    report_network ;;
    firmware)   report_firmware ;;
    interrupts) report_interrupts ;;
    kernel)     report_kernel ;;
    all)
        report_cpu
        report_memory
        report_firmware
        report_pci
        report_usb
        report_i2c
        report_block
        report_network
        report_interrupts
        report_kernel
        ;;
    *)
        printf 'Unknown report: %s\n' "$1"
        exit 1
        ;;
esac
