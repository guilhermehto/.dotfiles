#!/usr/bin/env bash
# PowerKit ships only the Dragon and Lotus variants of Kanagawa.
# Palette: https://github.com/rebelot/kanagawa.nvim

declare -gA THEME_COLORS=(
    [statusbar-bg]="#2a2a37"
    [statusbar-fg]="#dcd7ba"

    [session-bg]="#98bb6c"
    [session-fg]="#1f1f28"
    [session-prefix-bg]="#e6c384"
    [session-copy-bg]="#7fb4ca"
    [session-search-bg]="#98bb6c"
    [session-command-bg]="#957fb8"

    [window-active-base]="#957fb8"
    [window-inactive-base]="#363646"
    [window-zoomed-bg]="#7fb4ca"

    [pane-border-active]="#7e9cd8"
    [pane-border-inactive]="#54546d"

    [ok-base]="#2d4f67"
    [good-base]="#98bb6c"
    [info-base]="#7fb4ca"
    [warning-base]="#e6c384"
    [error-base]="#e46876"
    [disabled-base]="#727169"
    [neutral-base]="#54546d"

    [message-bg]="#2a2a37"
    [message-fg]="#dcd7ba"

    [selection-bg]="#2d4f67"
    [selection-fg]="#dcd7ba"
    [search-match-bg]="#e6c384"
    [search-match-fg]="#1f1f28"

    [popup-bg]="#2a2a37"
    [popup-fg]="#dcd7ba"
    [popup-border]="#7e9cd8"

    [menu-bg]="#2a2a37"
    [menu-fg]="#dcd7ba"
    [menu-selected-bg]="#98bb6c"
    [menu-selected-fg]="#1f1f28"
    [menu-border]="#7e9cd8"
)

export THEME_COLORS
