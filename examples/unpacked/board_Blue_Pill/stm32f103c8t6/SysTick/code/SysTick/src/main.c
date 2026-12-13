#include <stm32f1xx.h>
#include "sysclk.h"
#include "systickdelay.h"

int main(void)
{
    uint32_t i;

    // Configura o clock do sistema para 72 MHz
    // (Nota: No PlatformIO com CMSIS, SystemInit() já configura 72MHz automaticamente no boot)
    SetSysClockTo72();

    // Inicializa o timer SysTick
    sysTickDalayInit();

    /* 1. Habilita o clock do GPIOC */
    RCC->APB2ENR |= RCC_APB2ENR_IOPCEN;

    /* 2. Configura o pino PC13 como Saída Push-Pull 2MHz */
    GPIOC->CRH &= ~(GPIO_CRH_MODE13 | GPIO_CRH_CNF13); // Limpa os bits de PC13
    GPIOC->CRH |= GPIO_CRH_MODE13_1;                   // MODE13 = 10 (Output 2MHz), CNF13 = 00 (Push-Pull)

    /* Pisca o LED em PC13 10 vezes */
    for (i = 0; i < 10; i++) {
        GPIOC->ODR ^= GPIO_ODR_ODR13;
        sysTickDalay(500); // Aguarda 500ms
    }

    while (1) {
        // Tarefa não-bloqueante usando o contador do SysTick
        if (sysTickGet() == 0) {
            sysTickSet(1000);
            GPIOC->ODR ^= GPIO_ODR_ODR13;
        }
    }
}
