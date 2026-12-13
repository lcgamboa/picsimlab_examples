#include <stm32f1xx.h>

#define IN1 GPIO_ODR_ODR6
#define IN2 GPIO_ODR_ODR7
#define IN3 GPIO_ODR_ODR8
#define IN4 GPIO_ODR_ODR9

#define MOTOR_PINS_MASK (IN1 | IN2 | IN3 | IN4)

uint16_t StepSequence[8] = {IN1, IN1 | IN2, IN2, IN2 | IN3, IN3, IN3 | IN4, IN4, IN4 | IN1};
uint8_t MotorStep = 0;

void StepMotorInit(void) {
    // 1. Habilita o clock do GPIOB (e GPIOC caso use o LED PC13)
    RCC->APB2ENR |= RCC_APB2ENR_IOPBEN | RCC_APB2ENR_IOPCEN;

    // 2. Configura PB6 e PB7 como Saída Push-Pull 50MHz (Registrador CRL)
    GPIOB->CRL &= ~(GPIO_CRL_MODE6 | GPIO_CRL_CNF6 | GPIO_CRL_MODE7 | GPIO_CRL_CNF7);
    GPIOB->CRL |= (GPIO_CRL_MODE6_0 | GPIO_CRL_MODE6_1 | GPIO_CRL_MODE7_0 | GPIO_CRL_MODE7_1);

    // 3. Configura PB8 e PB9 como Saída Push-Pull 50MHz (Registrador CRH)
    GPIOB->CRH &= ~(GPIO_CRH_MODE8 | GPIO_CRH_CNF8 | GPIO_CRH_MODE9 | GPIO_CRH_CNF9);
    GPIOB->CRH |= (GPIO_CRH_MODE8_0 | GPIO_CRH_MODE8_1 | GPIO_CRH_MODE9_0 | GPIO_CRH_MODE9_1);

    // Coloca PC13 em nível baixo (mantido do seu código original)
    GPIOC->BSRR = GPIO_BSRR_BR13;
}

void StepMotorNextStep(void) {
    MotorStep++;
    if (MotorStep > 7)
        MotorStep = 0;

    // Atualiza apenas os pinos PB6..PB9 sem afetar o restante do GPIOB
    GPIOB->ODR = (GPIOB->ODR & ~MOTOR_PINS_MASK) | StepSequence[MotorStep];
}

void StepMotorPrevStep(void) {
    if (MotorStep > 0)
        MotorStep--;
    else
        MotorStep = 7;

    // Atualiza apenas os pinos PB6..PB9 sem afetar o restante do GPIOB
    GPIOB->ODR = (GPIOB->ODR & ~MOTOR_PINS_MASK) | StepSequence[MotorStep];
}

int main(void) {
    volatile int i;
    StepMotorInit();

    while (1) {
        StepMotorNextStep();
        /* delay */
        for (i = 0; i < 0x10000; i++);
    }
}
