#ifndef _SYSCLK_H_
#define _SYSCLK_H_

#include <stm32f1xx.h>

void SetSysClockTo72(void)
{
    __IO uint32_t StartUpCounter = 0, HSEStatus = 0;

    /* 1. Liga o oscilador externo HSE (cristal de 8MHz da Blue Pill) */
    RCC->CR |= RCC_CR_HSEON;

    /* Aguarda o HSE estabilizar (com timeout para não travar se o cristal falhar) */
    do
    {
        HSEStatus = RCC->CR & RCC_CR_HSERDY;
        StartUpCounter++;
    } while ((HSEStatus == 0) && (StartUpCounter != 0x5000));

    if ((RCC->CR & RCC_CR_HSERDY) != RESET)
    {
        /* 2. Habilita o Prefetch Buffer e configura 2 Wait States na Flash (Obrigatório para 72MHz!) */
        FLASH->ACR |= FLASH_ACR_PRFTBE;
        FLASH->ACR &= ~FLASH_ACR_LATENCY;
        FLASH->ACR |= FLASH_ACR_LATENCY_2;

        /* 3. Configura os divisores dos barramentos (Prescalers) */
        RCC->CFGR |= RCC_CFGR_HPRE_DIV1;   // HCLK  = SYSCLK (72 MHz)
        RCC->CFGR |= RCC_CFGR_PPRE2_DIV1;  // PCLK2 = HCLK   (72 MHz - APB2)
        RCC->CFGR |= RCC_CFGR_PPRE1_DIV2;  // PCLK1 = HCLK/2 (36 MHz - APB1, máx permitido é 36 MHz)

        /* 4. Configura o PLL: Fonte = HSE (8MHz), Multiplicador = 9 -> 72 MHz */
        RCC->CFGR &= ~(RCC_CFGR_PLLSRC | RCC_CFGR_PLLXTPRE | RCC_CFGR_PLLMULL);
        RCC->CFGR |= (RCC_CFGR_PLLSRC | RCC_CFGR_PLLMULL9);

        /* 5. Liga o PLL e aguarda ele travar (PLLRDY) */
        RCC->CR |= RCC_CR_PLLON;
        while ((RCC->CR & RCC_CR_PLLRDY) == 0)
        {
        }

        /* 6. Seleciona o PLL como fonte principal de clock do sistema (SYSCLK) */
        RCC->CFGR &= ~RCC_CFGR_SW;
        RCC->CFGR |= RCC_CFGR_SW_PLL;

        /* Aguarda até o hardware confirmar que o PLL está ativo como SYSCLK */
        while ((RCC->CFGR & RCC_CFGR_SWS) != RCC_CFGR_SWS_PLL)
        {
        }

        /* Atualiza a variável global padrão do CMSIS para 72.000.000 Hz */
        SystemCoreClockUpdate();
    }
    else
    {
        /* Se o cristal externo (HSE) falhar, entra em loop infinito */
        while (1)
        {
        }
    }
}

#endif /* _SYSCLK_H_ */
