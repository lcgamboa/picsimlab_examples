#include <stm32f1xx.h>

int main(void)
{
  volatile int i;

  /* 1. Habilita o clock dos barramentos GPIOB e GPIOC */
  RCC->APB2ENR |= RCC_APB2ENR_IOPCEN | RCC_APB2ENR_IOPBEN;

  /* 2. Configura PC13 como Saída Push-Pull 50MHz */
  GPIOC->CRH &= ~(GPIO_CRH_MODE13 | GPIO_CRH_CNF13); // Limpa bits de PC13
  GPIOC->CRH |= GPIO_CRH_MODE13_0 | GPIO_CRH_MODE13_1; // Output 50MHz, Push-Pull (CNF = 00)

  /* Coloca PC13 em nível baixo ("0") */
  GPIOC->BSRR = GPIO_BSRR_BR13;

  /* 3. Configura PB0 como Entrada com Pull-Up (IPU) */
  GPIOB->CRL &= ~(GPIO_CRL_MODE0 | GPIO_CRL_CNF0); // Limpa bits de PB0 (Input mode = 00)
  GPIOB->CRL |= GPIO_CRL_CNF0_1; // Input com pull-up/pull-down (CNF = 10)
  GPIOB->BSRR = GPIO_BSRR_BS0;   // Ativa resistor de Pull-Up interno em PB0

  while (1) {
    /* Lê o pino PB0 (IDR) */
    if ((GPIOB->IDR & GPIO_IDR_IDR0) != 0) {
      /* Inverte PC13 */
      GPIOC->ODR ^= GPIO_ODR_ODR13;
      for (i = 0; i < 0x100000; i++);

      /* Inverte PC13 novamente */
      GPIOC->ODR ^= GPIO_ODR_ODR13;
      for (i = 0; i < 0x100000; i++);
    }
    else {
      /* Coloca PC13 em nível alto ("1") */
      GPIOC->BSRR = GPIO_BSRR_BS13;
    }
  }
}
