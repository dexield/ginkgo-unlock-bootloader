@echo off
chcp 65001 > nul
title Полный Автоматический Анлок Redmi Note 8 (ginkgo)
cls

echo =================================================================
echo   EDL Unlock Bootloader Ginkgo  
echo =================================================================
echo.
echo ШАГ 1: Подключите телефон в режиме EDL через TestPoint (Порт COM3).
echo.
pause

echo.
echo [1/6] Инициализация протокола Sahara и загрузка шланга...
QSaharaServer.exe -p \\.\COM3 -s 13:firehose
if %errorlevel% neq 0 (
    echo.
    echo [ОШИБКА] Не удалось отправить загрузчик по протоколу Sahara!
    echo Передерните АКБ телефона, заново замкните TestPoint и повторите.
    goto exit
)
timeout /t 2 > nul

echo.
echo [2/6] Запись инженерного раздела devinfo...
emmcdl.exe -p COM3 -f firehose -b devinfo devinfo_0.bin
if %errorlevel% neq 0 goto flash_error

echo.
echo [3/6] Запись инженерного раздела загрузчика (abl)...
emmcdl.exe -p COM3 -f firehose -b abl abl_0.bin
if %errorlevel% neq 0 goto flash_error

echo.
echo [4/6] Запись инженерного раздела инициализации (xbl)...
emmcdl.exe -p COM3 -f firehose -b xbl xbl_0.bin
if %errorlevel% neq 0 goto flash_error

echo.
echo -----------------------------------------------------------------
echo [ОК] Инженерные файлы успешно залиты в EDL!
echo -----------------------------------------------------------------
echo.
echo ШАГ 2: Переходим к срыву блокировки:
echo 1. Отключите USB-кабель от телефона.
echo 2. Физически ОТСОЕДИНИТЕ и верните шлейф аккумулятора (АКБ).
echo 3. Зажмите кнопки [Громкость Минус] и [Питание]. Держите до появления Зайца.
echo 4. Подключите USB-кабель обратно к ПК.
echo.
echo Ожидание подключения телефона в режиме FASTBOOT...
echo Скрипт продолжится автоматически, как только ПК увидит устройство.
echo.

:wait_fastboot
fastboot.exe devices 2>nul | findstr /r /c:"fastboot$" >nul
if %errorlevel% neq 0 (
    timeout /t 1 > nul
    goto wait_fastboot
)

echo [5/6] Телефон обнаружен в режиме Fastboot! Срываем блокировку...
timeout /t 1 > nul

fastboot.exe flashing unlock
timeout /t 1 > nul
fastboot.exe flashing unlock_critical
timeout /t 2 > nul

echo.
echo [6/6] Проверка финального статуса разблокировки загрузчика...
echo -----------------------------------------------------------------
fastboot.exe oem device-info
echo -----------------------------------------------------------------
echo.
echo =================================================================
echo [ВНИМАНИЕ! КРИТИЧЕСКИ ВАЖНО!] Загрузчик успешно РАЗБЛОКИРОВАН!
echo =================================================================
echo Телефон сейчас находится в инженерном состоянии "полу-Mi A3".
echo Если вы просто включите его — будет бутлуп или черный экран!
echo.
echo ЧТО ДЕЛАТЬ ДАЛЬШЕ ПРЯМО СЕЙЧАС:
echo 1. Не отключая телефон от Fastboot, вам необходимо ПРОШИТЬ СТОКОВУЮ ОС.
echo.
goto exit

:flash_error
echo.
echo [ОШИБКА] Произошел сбой при записи разделов через emmcdl!
echo Проверьте подключение кабеля, передерните АКБ и проверьте порт COM3.
echo.

:exit
pause
