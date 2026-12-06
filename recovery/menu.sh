#!/bin/sh
# Architecture design: Li Ao <opensource@s.aoo.bike>
# Interactive management menu for the Aether Linux recovery console.

. /recovery/lib.sh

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
        printf '   9) Manage software packages\n'
        printf '\n'
        printf '   0) Restart this menu\n'
        printf '\n'
        printf 'Select: '
        read -r _choice
        case "$_choice" in
            1) /recovery/tabs.sh ;;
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
            9) /recovery/packages.sh ;;
            0) return ;;
            *) printf '\nInvalid selection.\n'; sleep 1 ;;
        esac
    done
}

main_menu
