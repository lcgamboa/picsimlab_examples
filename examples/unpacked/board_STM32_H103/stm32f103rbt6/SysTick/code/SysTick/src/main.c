#include <stm32f1xx.h>


void init_led(void)
{

    RCC->APB2ENR |= RCC_APB2ENR_IOPCEN;

    GPIOC->CRH &= ~(GPIO_CRH_MODE12 | GPIO_CRH_CNF12);
    GPIOC->CRH |= (GPIO_CRH_MODE12_0 | GPIO_CRH_MODE12_1);
}

void init_button(void)
{
    RCC->APB2ENR |= RCC_APB2ENR_IOPAEN;
    GPIOA->CRL &= ~(GPIO_CRL_MODE0 | GPIO_CRL_CNF0);
    GPIOA->CRL |= GPIO_CRL_CNF0_0;
}

void SysTick_Handler(void)
{
    GPIOC->ODR ^= GPIO_ODR_ODR12;
}

int main(void)
{
    int last_button_state, new_button_state;
    uint32_t hclk_ticks_per_sec, ext_clock_ticks_per_sec;

    init_led();
    init_button();


    hclk_ticks_per_sec = SystemCoreClock;
    ext_clock_ticks_per_sec = hclk_ticks_per_sec / 8;

    if (SysTick_Config(ext_clock_ticks_per_sec))
    {
        while (1);
    }

    last_button_state = GPIOA->IDR & GPIO_IDR_IDR0;
    while (1) {
        new_button_state = GPIOA->IDR & GPIO_IDR_IDR0;
        if (new_button_state ^ last_button_state) {
            if (new_button_state) {
                SysTick->CTRL ^= SysTick_CTRL_CLKSOURCE_Msk;
            }
        }
        last_button_state = new_button_state;
    }
}
