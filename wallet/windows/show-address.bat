@echo off
chcp 65001 >nul
title CGNI Wallet — address
cd /d "%~dp0"
set /p PASS=Пароль кошелька: 
cgni-wallet-cli.exe --testnet --wallet-file wallet --password "%PASS%" --command address
pause
