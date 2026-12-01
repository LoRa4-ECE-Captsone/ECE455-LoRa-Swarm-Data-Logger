#pragma once

#include <stdint.h>

// DS18B20 ROM codes of the temperature string, in physical order along the string (position 1 first).
// Every entry's last byte is the Dallas CRC8 of the first seven; re-check it when replacing a probe.
static const uint8_t TEMP_STRING_ROMS[][8] = {
    {0x28, 0xDD, 0xCC, 0xDE, 0x00, 0x00, 0x00, 0x87}, // 1
    {0x28, 0x41, 0x90, 0xDC, 0x00, 0x00, 0x00, 0xF8}, // 2
    {0x28, 0x6B, 0xC9, 0xDF, 0x00, 0x00, 0x00, 0x6F}, // 3
    {0x28, 0xE1, 0x2B, 0xDF, 0x00, 0x00, 0x00, 0x13}, // 4
    {0x28, 0x95, 0x03, 0xDE, 0x00, 0x00, 0x00, 0x1E}, // 5
};
static constexpr uint8_t TEMP_STRING_COUNT = sizeof(TEMP_STRING_ROMS) / sizeof(TEMP_STRING_ROMS[0]);

// Per-probe correction in degC, added to each reading (same order as above). Measured with all probes in one bath.
static const float TEMP_STRING_OFFSETS_C[] = {0.0f, -10.0f, 0.0f, 0.0f, 0.0f};
static_assert(sizeof(TEMP_STRING_OFFSETS_C) / sizeof(TEMP_STRING_OFFSETS_C[0]) == TEMP_STRING_COUNT,
              "One offset per probe in TEMP_STRING_ROMS");
