#include <stm32f1xx.h>
#include "n3310.h"
#include "picture.h"

int main(void)
{
    volatile int i;

    // === REMAP ===
    // 1. Habilita o clock do AFIO (Alternate Function I/O)
    RCC->APB2ENR |= RCC_APB2ENR_AFIOEN;

    // 2. Desabilita o JTAG-DP e mantém o SW-DP ativo (libera os pinos PB3, PB4 e PA15 para uso como GPIO)
    // Equivalente a: GPIO_PinRemapConfig(GPIO_Remap_SWJ_JTAGDisable, ENABLE);
    AFIO->MAPR &= ~AFIO_MAPR_SWJ_CFG;          // Limpa os bits SWJ_CFG[2:0]
    AFIO->MAPR |= AFIO_MAPR_SWJ_CFG_JTAGDISABLE; // Define 010 (JTAG-DP Disabled, SW-DP Enabled)
    // =============

    LcdInit();
    LcdClear();
    LcdImage(Picture);
    LcdUpdate();

    // Delay
    for (i = 0; i < 0x8000000; i++);

    LcdClear();

    LcdGotoXYFont(1, 1);
    LcdStr(FONT_1X, (unsigned char *)"Hello World!");

    LcdGotoXYFont(1, 4);
    LcdStr(FONT_2X, (unsigned char *)"Hello!");

    LcdUpdate();

    while (1)
    {
        // LcdPixel(10, 10, PIXEL_ON);
        // LcdUpdate();
    }
}
