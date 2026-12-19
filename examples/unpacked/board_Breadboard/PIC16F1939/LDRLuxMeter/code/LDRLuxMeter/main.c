#include "config.h"
#include "lcd.h"
#include "itoa.h"
#include "lux_table.h"

void setup() {
    lcd_init();
    lcd_cmd(L_NCR);
    lcd_str("LDR Lux meter");
}

unsigned int val;
char buff[6];

void loop() {
    unsigned int lux;

    val = adc_sample(0);
    utoa(val, buff);
    lcd_cmd(L_L2);
    lcd_str(buff + 1);

    lux = lux_table[val & 0x03FF];
    utoa(lux, buff);
    lcd_cmd(L_L2 + 6);
    lcd_str("Lux=");
    lcd_str(buff);
    if ((val > 0) && (val < 16))
        lcd_str("k");
    else
        lcd_str(" ");
}
