#!/bin/sh
# Architecture design: Li Ao <opensource@s.aoo.bike>
# Tabbed system information view for the Aether Linux recovery console.
# Left/Right arrow keys switch tabs immediately (no Enter required).

. /recovery/lib.sh

TAB_LABELS="All CPU Mem PCI USB I2C Disk Net FW IRQ Kern"
TAB_SECTIONS="all cpu memory pci usb i2c block network firmware interrupts kernel"
ESC_CHAR=$(printf '\033')

set -- $TAB_LABELS
TAB_COUNT=$#

# Print the Nth whitespace-separated word from the given list.
nth() {
    _nth_index="$1"
    shift
    while [ "$_nth_index" -gt 1 ]; do
        shift
        _nth_index=$((_nth_index - 1))
    done
    printf '%s' "$1"
}

draw_tabs() {
    _draw_i=1
    set -- $TAB_LABELS
    for _draw_label in "$@"; do
        if [ "$_draw_i" -eq "$current_tab" ]; then
            printf '[%s]' "$_draw_label"
        else
            printf ' %s ' "$_draw_label"
        fi
        printf ' '
        _draw_i=$((_draw_i + 1))
    done
}

# Read one navigation key. Arrow keys arrive as ESC [ C / ESC [ D (or ESC O C/D).
# h/l are accepted as fallbacks for terminals without arrow-key support.
read_nav_key() {
    stty -echo -icanon min 1 time 0 2>/dev/null || stty -echo -icanon 2>/dev/null || true
    _key=$(dd bs=1 count=1 2>/dev/null)
    case "$_key" in
        "$ESC_CHAR")
            _key2=$(dd bs=1 count=1 2>/dev/null)
            case "$_key2" in
                '['|'O')
                    _key3=$(dd bs=1 count=1 2>/dev/null)
                    case "$_key3" in
                        C) _result=right ;;
                        D) _result=left ;;
                        *) _result=other ;;
                    esac
                    ;;
                *) _result=other ;;
            esac
            ;;
        h|H) _result=left ;;
        l|L) _result=right ;;
        q|Q) _result=quit ;;
        '')  _result=eof ;;
        *)   _result=other ;;
    esac
    stty sane 2>/dev/null || true
    printf '%s' "$_result"
}

current_tab=1

while true; do
    header
    printf '%s\n' "System Information"
    printf '\n'
    draw_tabs
    printf '\n'
    printf '%s\n' "------------------------------------------------------------"
    printf '\n'

    _section=$(nth "$current_tab" $TAB_SECTIONS)
    _label=$(nth "$current_tab" $TAB_LABELS)
    section "$_label"
    /recovery/info.sh "$_section"

    printf '\n'
    printf '%s\n' "------------------------------------------------------------"
    printf 'Left/Right arrows: switch tab    h/l: switch tab    q: back to menu\n'

    _nav=$(read_nav_key)
    case "$_nav" in
        right)
            current_tab=$((current_tab + 1))
            [ "$current_tab" -gt "$TAB_COUNT" ] && current_tab=1
            ;;
        left)
            current_tab=$((current_tab - 1))
            [ "$current_tab" -lt 1 ] && current_tab="$TAB_COUNT"
            ;;
        quit|eof)
            exit 0
            ;;
        *) ;;
    esac
done
