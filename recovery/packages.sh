#!/bin/sh
# Architecture design: Li Ao <opensource@s.aoo.bike>
# Package management submenu for the Aether Linux recovery console.
# Delegates all type/lock enforcement to /recovery/installer.sh.

. /recovery/lib.sh

require_installed_os() {
    if ! grep -q ' /mnt/aether ' /proc/mounts 2>/dev/null; then
        printf '\nMount the installed OS first (main menu option 2).\n'
        return 1
    fi
    return 0
}

package_menu() {
    while true; do
        header
        printf 'Software Packages\n'
        printf '\n'
        printf '   1) List packages on the installation DVD\n'
        printf '   2) Install a package into the installed OS\n'
        printf '   3) Remove a package from the installed OS\n'
        printf '   4) Verify persistent packages\n'
        printf '\n'
        printf '   0) Back to main menu\n'
        printf '\n'
        printf 'Select: '
        read -r _choice
        case "$_choice" in
            1)
                /recovery/installer.sh list
                pause
                ;;
            2)
                require_installed_os || { pause; continue; }
                printf 'Package name: '
                read -r _name
                [ -n "$_name" ] && AETHER_ROOT=/mnt/aether /recovery/installer.sh install "$_name"
                pause
                ;;
            3)
                require_installed_os || { pause; continue; }
                printf 'Package name: '
                read -r _name
                [ -n "$_name" ] && AETHER_ROOT=/mnt/aether /recovery/installer.sh remove "$_name"
                pause
                ;;
            4)
                require_installed_os || { pause; continue; }
                AETHER_ROOT=/mnt/aether /recovery/installer.sh verify
                pause
                ;;
            0) return ;;
            *) printf '\nInvalid selection.\n'; sleep 1 ;;
        esac
    done
}

package_menu
