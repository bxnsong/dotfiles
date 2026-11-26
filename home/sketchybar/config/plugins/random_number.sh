#!/usr/bin/env zsh

VALUE=$(( RANDOM % 100 ))
REMAINING=$(( 99 - VALUE ))

# Blend light red (ffacb8) into green (a6da95).
RED=$(( (0xff * REMAINING + 0xa6 * VALUE) / 99 ))
GREEN=$(( (0xac * REMAINING + 0xda * VALUE) / 99 ))
BLUE=$(( (0xb8 * REMAINING + 0x95 * VALUE) / 99 ))
COLOR=$(printf '0xff%02x%02x%02x' "$RED" "$GREEN" "$BLUE")

sketchybar --set "$NAME" \
    icon.color="$COLOR" \
    label="$VALUE" \
    label.color="$COLOR"
