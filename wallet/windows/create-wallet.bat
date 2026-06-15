@echo off
chcp 65001 >nul
title CGNI Wallet — create
cd /d "%~dp0"

if not exist "cgni-wallet-cli.exe" (
  echo Файл cgni-wallet-cli.exe не найден. Распакуй полный архив cgni-wallet-win64.zip
  pause
  exit /b 1
)

set /p PASS=Придумай пароль для кошелька: 
echo.
echo Создаём кошелёk testnet CGNI...
echo ЗАПИШИ 25 слов seed когда появятся!
echo.

cgni-wallet-cli.exe --testnet --generate-new-wallet wallet --password "%PASS%" --mnemonic-language English

echo.
echo --- Твой адрес ---
cgni-wallet-cli.exe --testnet --wallet-file wallet --password "%PASS%" --command address
echo.
echo Seed сохранён в файле wallet.keys — бэкап на бумагу обязателен.
pause
