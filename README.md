# Мигалка на SPL для STM32F103C6

[Мигалка на SPL и где искать документацию](https://bakineugene.github.io/blog/2025-12-08-Stm32/) — статья в блоге.

В [main.c](main.c) тактирование порта C включается через RCC, а вывод PC13 настраивается через GPIO. На плате со светодиодом, подключённым к питанию через резистор, низкий уровень на PC13 зажигает светодиод, высокий — гасит. Включённым он остаётся примерно в пять раз дольше, чем выключенным. Аргумент `delay()` задаёт число итераций цикла.

## Плата

- STM32F103C6 (Low Density), 32 Кбайт Flash и 10 Кбайт ОЗУ.
- Внешний кварц 8 МГц. При успешном запуске HSE функция `SystemInit()` из комплекта SPL 3.5.0 настраивает PLL на 72 МГц до входа в `main()`.

## Зависимости

Для сборки нужны GNU Make, Arm GNU Toolchain (`arm-none-eabi-gcc`, `objcopy` и `size` с тем же префиксом) и Standard Peripheral Library для STM32F10x.

Из архива [STSW-STM32054](https://www.st.com/en/embedded-software/stsw-stm32054.html) скопируйте каталог `Libraries` в `STM32F10x/` в корне проекта. Для поиска архива SPL 3.5.0 пригодится запрос `STM32F10x_StdPeriph_Lib_V3.5.0`.

Можно взять [проверенную версию SPL 3.5.0 на GitHub](https://github.com/Derppening/stm32f103/tree/8d3bb1ba4a6cbc5ffa9bbf51b585af3a8f65b233/lib). В свежем клоне проекта выполните из его корня следующие команды.

```sh
git clone https://github.com/Derppening/stm32f103.git STM32F10x
git -C STM32F10x checkout 8d3bb1ba4a6cbc5ffa9bbf51b585af3a8f65b233
ln -s lib STM32F10x/Libraries
```

В обоих случаях Makefile ожидает такую структуру каталогов.

```text
STM32F10x/Libraries/
├── CMSIS/CM3/
│   ├── CoreSupport/
│   └── DeviceSupport/ST/STM32F10x/startup/gcc_ride7/startup_stm32f10x_ld.s
└── STM32F10x_StdPeriph_Driver/
    ├── inc/
    └── src/
```

## Сборка и прошивка

```sh
make -j4
```

В корне проекта появятся `firmware.elf`, `firmware.bin` и `firmware.hex`. С GCC 13.2.1, SPL 3.5.0 из указанного репозитория и оптимизацией `-O2` размер `firmware.bin` составил 2396 байт.

Для прошивки подключите ST-Link V2 по SWD и установите OpenOCD. Если в вашей версии OpenOCD есть файл `interface/stlink-v2.cfg`, выполните следующую команду.

```sh
make flash
```

Для версий с общим файлом `interface/stlink.cfg` подойдёт следующая команда.

```sh
openocd -f interface/stlink.cfg -f target/stm32f1x.cfg \
  -c "program firmware.bin verify reset exit 0x08000000"
```

Для очистки результатов сборки выполните `make clean`.
