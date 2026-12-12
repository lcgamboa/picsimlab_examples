/*
    MIT License

    Copyright (c) 2018-2019, Alexey Dynda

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

#include "ninja.h"
#include "sprites.h"

Ninja ninja({117, 16});

void Ninja::move(const NanoPoint &target)
{
    static uint8_t hstepPhase = 0;
    bool animated = false;
    uint8_t direction = BUTTON_NONE;
    uint8_t bottomBlock = block_at(bottom());
    uint8_t feetBlock = block_at(bottom() + (NanoPoint){0,1});
    uint8_t handBlock = block_at(top());
    uint8_t centerBlock = block_at(center());
    uint8_t rightBlock = block_at(right());
    uint8_t leftBlock = block_at(left());
    if ( !isSolid(feetBlock) &&
         (!isPipe(handBlock) || !isPipe(bottomBlock)) )
    {
        moveTo( { snap_block_x(center().x), m_rect.p1.y + 2 } );
        setBitmap( &playerFlyingImage[MAN_ANIM_FLYING][m_animation][0] );
        animated = true;
    }
    else
    {
        if (target.y < m_rect.p1.y - 2)
        {
            bool right = true;
            bool left = true;
            // search for stairs
            for (int16_t i=0; i < 130; i=i+BLOCK_W)
            {
                if (right)
                {
                    uint8_t block = block_at(center() + (NanoPoint){i,0});
                    if (!isWalkable(block)) { right = false; }
                    if (isStair(block)) { direction = BUTTON_RIGHT; break; }
                }
                if (left)
                {
                    uint8_t block = block_at(center() - (NanoPoint){i,0});
                    if (!isWalkable(block)) { left = false; }
                    if (isStair(block)) { direction = BUTTON_LEFT; break; }
                }
            }
            if (isStair(centerBlock) || isStair(bottomBlock)) direction = BUTTON_UP;
        }
        else if (target.y > m_rect.p1.y + 2)
        {
            if (isPipe(handBlock))
            {
                direction = BUTTON_DOWN;
            }
            else
            {
                bool right = true;
                bool left = true;
                // search for stairs
                for (int16_t i=0; i < 130; i=i+BLOCK_W)
                {
                    if (right)
                    {
                        uint8_t block = block_at(center() + (NanoPoint){i,0});
                        if (!isWalkable(block)) right = false;
                        else
                        {
                            block = block_at(bottom() + (NanoPoint){i,1});
                            if (isWalkable(block)) { direction = BUTTON_RIGHT; break; }
                        }
                    }
                    if (left)
                    {
                        uint8_t block = block_at(center() - (NanoPoint){i,0});
                        if (!isWalkable(block)) left = false;
                        else
                        {
                            block = block_at(bottom() + (NanoPoint){-i,1});
                            if (isWalkable(block)) { direction = BUTTON_LEFT; break; }
                        }
                    }
                }
                if (isWalkable(feetBlock)) direction = BUTTON_DOWN;
            }
        }
        else if (target.x > m_rect.p1.x)
        {
            if (isWalkable(rightBlock)) direction = BUTTON_RIGHT;
        }
        else if (target.x < m_rect.p1.x)
        {
            if (isWalkable(leftBlock)) direction = BUTTON_LEFT;
        }
        switch (direction)
        {
            case BUTTON_RIGHT:
                moveBy( { next_hstep(hstepPhase), 0 } );
                if (isPipe(centerBlock))
                    setBitmap( &playerFlyingImage[MAN_ANIM_RIGHT_PIPE][m_animation][0] );
                else
                    setBitmap( &playerFlyingImage[MAN_ANIM_RIGHT][m_animation][0] );
                animated = true;
                break;
            case BUTTON_LEFT:
                moveBy( { -(lcdint_t)next_hstep(hstepPhase), 0 } );
                if (isPipe(centerBlock))
                    setBitmap( &playerFlyingImage[MAN_ANIM_LEFT_PIPE][m_animation][0] );
                else
                    setBitmap( &playerFlyingImage[MAN_ANIM_LEFT][m_animation][0] );
                animated = true;
                break;
            case BUTTON_UP:
                moveTo( { snap_block_x(top().x), top().y - 2 } );
                setBitmap( &playerFlyingImage[MAN_ANIM_UP][m_animation][0] );
                animated = true;
                break;
            case BUTTON_DOWN:
                moveTo( { snap_block_x(top().x), top().y + 2 } );
                setBitmap( &playerFlyingImage[MAN_ANIM_DOWN][m_animation][0] );
                animated = true;
                break;
            default:
                break;
        }
    }
    if (animated && ((uint16_t)(millis() - m_animationTs) > 150))
    {
        m_animationTs = millis();
        m_animation = m_animation ? 0 : 1;
    }
}

void Ninja::reset()
{
    m_animation = 0;
    m_animationTs = millis();
    moveTo( { 117, 16 } );
    setBitmap( &playerFlyingImage[MAN_ANIM_FLYING][0][0] );
}

void Ninja::draw()
{
    getTiler().getCanvas().setColor(RGB_COLOR16(64,64,255));
    NanoFixedSprite::draw();
}
