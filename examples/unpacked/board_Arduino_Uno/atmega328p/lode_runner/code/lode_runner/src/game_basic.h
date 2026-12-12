/*
    MIT License

    Copyright (c) 2018, Alexey Dynda

    Permission is hereby granted, free of charge, to any person obtaining a copy
    of this software and associated documentation files (the "Software"), to deal
    in the Software without restriction, including without limitation the rights
    to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
    copies of the Software, and to permit persons to whom the Software is
    furnished to do so, subject to the following conditions:

    The above copyright notice and this permission notice shall be included in all
    copies or substantial portions of the Software.

    THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
    IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
    FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
    AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
    LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
    OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
    SOFTWARE.
*/

#pragma once

// 30 rows of 8-px tiles are needed for the 240-px-high landscape screen.
#define NE_MAX_TILE_ROWS 30
#include "lcdgfx.h"

#define B_WIDTH  24
#define B_HEIGHT 14
#define BLOCK_W 13
#define BLOCK_H 16

// Uncomment the line you need for your display
typedef DisplayILI9341_240x320x16_SPI GraphicsDisplay;
//typedef DisplaySSD1331_96x64x8_SPI GraphicsDisplay;
//typedef DisplaySSD1306_128x64_I2C GraphicsDisplay;
//typedef DisplaySSD1306_128x64_SPI GraphicsDisplay;
//typedef DisplayPCD8544_84x48_SPI GraphicsDisplay;
//typedef DisplayST7735_128x160_SPI GraphicsDisplay;
//typedef DisplayIL9163_128x160_SPI GraphicsDisplay;

// 32x16 tiles are required for a 320-pixel-wide landscape screen.
// NanoEngine16 uses 16x16 tiles, but its refresh bitmap has only 16
// columns, so the last 4 tiles (64 px) of a 320-px line would never
// be marked for redraw.
typedef NanoEngine<NanoCanvas<32,8,16>, GraphicsDisplay> GraphicsEngine;

extern uint8_t gameField[];
extern void resetGameField();
extern GraphicsDisplay display;
extern GraphicsEngine engine;

static inline bool isWalkable(uint8_t type)          { return (type == 0) || (type == 2) || (type == 3) || (type == 4); }
static inline bool isSolid(uint8_t type)             { return (type == 1) || (type == 2) || (type == 5); }
static inline bool isPipe(uint8_t type)              { return type == 3; }
static inline bool isGold(uint8_t type)              { return type == 4; }
static inline bool isStair(uint8_t type)             { return type == 2; }

static inline uint16_t block_index(const NanoPoint& block)
{
    return block.x + block.y * B_WIDTH;
}

static inline NanoPoint pos_to_block(const NanoPoint& pos)
{
    return { (lcdint_t)(pos.x / BLOCK_W), (lcdint_t)(pos.y / BLOCK_H) };
}

static inline NanoPoint block_to_pos(const NanoPoint& block)
{
    return { (lcdint_t)(block.x * BLOCK_W), (lcdint_t)(block.y * BLOCK_H) };
}

static inline NanoRect rect_to_blocks(const NanoRect& rect)
{
    return { pos_to_block(rect.p1), pos_to_block(rect.p2) };
}

static inline lcdint_t snap_block_x(lcdint_t x)
{
    return (x / BLOCK_W) * BLOCK_W;
}

/* Horizontal speed: 13 px per 8 frames, matching the original
 * 8-px block / 1-px-per-frame speed. */
static inline lcdint_t next_hstep(uint8_t &phase)
{
    static const uint8_t steps[8] = { 2, 2, 2, 2, 2, 1, 1, 1 };
    lcdint_t step = steps[phase & 0x07];
    phase = (phase + 1) & 0x07;
    return step;
}

static inline uint8_t block_value(const NanoPoint& block)
{
    uint16_t index = block_index(block);
    if (index >= B_WIDTH*B_HEIGHT) index = 0;
    return gameField[index];
}

static inline uint8_t block_at(const NanoPoint& p)
{
    return block_value(pos_to_block(p));
}

static inline void set_block_at(const NanoPoint& p, uint8_t v)
{
    uint16_t index = block_index(pos_to_block(p));
    if (index >= B_WIDTH*B_HEIGHT) index = 0;
    gameField[index] = v;
}

