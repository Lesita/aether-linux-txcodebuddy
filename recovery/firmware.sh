#!/bin/sh
# Architecture design: Li Ao <opensource@s.aoo.bike>
# Reboot into the UEFI firmware setup utility.
#
# Uses the standard EFI_OS_INDICATIONS_BOOT_TO_FW_UI bit in the OsIndications
# UEFI variable, then performs a reboot. Supported by most x86-64 UEFI firmware.

. /recovery/lib.sh

EFI_GUID="8be4df61-93ca-11d2-aa0d-00e098032b8c"
EFIVARS="/sys/firmware/efi/efivars"
VAR="$EFIVARS/OsIndications-$EFI_GUID"

# Emit binary bytes from a hex string (two characters per byte).
emit_hex() {
    _hex="$1"
    while [ -n "$_hex" ]; do
        _byte="${_hex:0:2}"
        printf "\\$(printf '%03o' "0x$_byte")"
        _hex="${_hex:2}"
    done
}

if [ ! -d /sys/firmware/efi ]; then
    printf 'This boot is not UEFI; firmware setup cannot be requested.\n'
    printf 'Boot the image in UEFI mode and try again.\n'
    exit 1
fi

mkdir -p "$EFIVARS" 2>/dev/null
mount -t efivarfs efivarfs "$EFIVARS" 2>/dev/null || true

if [ ! -d "$EFIVARS" ]; then
    printf 'efivarfs is unavailable; enable CONFIG_EFIVAR_FS in the kernel.\n'
    exit 1
fi

# Attributes = NV|BS|RT (0x00000007); value bit 0 = BOOT_TO_FW_UI.
_default="070000000100000000000000"

if [ -e "$VAR" ]; then
    _raw=$(hexdump -v -e '1/1 "%02x"' "$VAR" 2>/dev/null)
    if [ ${#_raw} -ge 24 ]; then
        _attrs="${_raw:0:8}"
        _value="${_raw:8:16}"
        _first="${_value:0:2}"
        _newfirst=$(printf '%02x' $((0x$_first | 1)))
        _payload="$_attrs$_newfirst${_value:2}"
    else
        _payload="$_default"
    fi
else
    _payload="$_default"
fi

printf 'Requesting UEFI firmware setup on next boot...\n'
if emit_hex "$_payload" > "$VAR" 2>/dev/null; then
    sync
    printf 'Rebooting into firmware setup now.\n'
    sleep 1
    reboot -f
else
    printf 'Could not write %s\n' "$VAR"
    printf 'Firmware may block this variable, or efivarfs may be read-only.\n'
    printf 'You can still enter setup directly from the firmware boot menu.\n'
    exit 1
fi
