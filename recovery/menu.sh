#!/bin/sh
# Interactive management menu for the Aether Linux recovery console.

. /recovery/lib.sh

info_menu() {
    while true; do
        header
        printf '%s\n' "System Information"
        printf '\n'
        printf '   1) Full report\n'
        printf '   2) CPU\n'
        printf '   3) Memory\n'
        printf '   4) PCI devices\n'
        printf '   5) USB devices\n'
        printf '   6) I2C adapters and devices\n'
        printf '   7) Block devices and disks\n'
        printf '   8) Network interfaces\n'
        printf '   9) Firmware and board (UEFI / DMI)\n'
        printf '  10) Interrupts and modules\n'
        printf '  11) Kernel version and recent messages\n'
        printf '\n'
        printf '   0) Back to main menu\n'
        printf '\n'
        printf 'Select: '
        read -r _choice
        case "$_choice" in
            1) /recovery/info.sh all ;;
            2) /recovery/info.sh cpu ;;
            3) /recovery/info.sh memory ;;
            4) /recovery/info.sh pci ;;
            5) /recovery/info.sh usb ;;
            6) /recovery/info.sh i2c ;;
            7) /recovery/info.sh block ;;
            8) /recovery/info.sh network ;;
            9) /recovery/info.sh firmware ;;
            10) /recovery/info.sh interrupts ;;
            11) /recovery/info.sh kernel ;;
            0) return ;;
            *) printf '\nInvalid selection.\n' ;;
        esac
        pause
    done
}

main_menu() {
    while true; do
        header
        printf '   1) Show system information\n'
        printf '   2) Mount the installed Aether OS\n'
        printf '   3) Unmount the installed Aether OS\n'
        printf '   4) Open a shell inside the installed OS (chroot)\n'
        printf '   5) Open a recovery shell\n'
        printf '   6) Reboot\n'
        printf '   7) Power off\n'
        printf '   8) Reboot into UEFI firmware setup\n'
        printf '\n'
        printf '   0) Restart this menu\n'
        printf '\n'
        printf 'Select: '
        read -r _choice
        case "$_choice" in
            1) info_menu ;;
            2) /recovery/mount.sh mount; pause ;;
            3) /recovery/mount.sh unmount; pause ;;
            4) /recovery/mount.sh chroot; pause ;;
            5)
                printf '\nRecovery shell. Type "exit" to return to the menu.\n'
                /bin/sh
                ;;
            6) reboot -f ;;
            7) poweroff -f ;;
            8) /recovery/firmware.sh; pause ;;
            0) return ;;
            *) printf '\nInvalid selection.\n'; sleep 1 ;;
        esac
    done
}

main_menu
