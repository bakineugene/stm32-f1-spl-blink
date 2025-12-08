#include "stm32f10x.h"

void delay(volatile uint32_t n) {
    while (--n) {
        __asm__("nop");
    }
}

int main(void) {
    RCC_APB2PeriphClockCmd(RCC_APB2Periph_GPIOC, ENABLE);

    GPIO_InitTypeDef gpio;
    gpio.GPIO_Pin   = GPIO_Pin_13;
    gpio.GPIO_Mode  = GPIO_Mode_Out_PP;   // Push-pull
    gpio.GPIO_Speed = GPIO_Speed_2MHz;

    GPIO_Init(GPIOC, &gpio);

    while (1) {
        GPIO_ResetBits(GPIOC, GPIO_Pin_13);
        delay(5000000);

        GPIO_SetBits(GPIOC, GPIO_Pin_13);
        delay(1000000);
    }
}

