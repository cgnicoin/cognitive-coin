# Майнинг CGNI на Windows

## Быстрый старт

1. Создай кошелёk → [wallet-windows.md](wallet-windows.md)  
2. Скопируй **адрес** (строка `cm4i...`)  
3. Запусти скрипт из репо:

```powershell
cd miners\windows
.\mine.ps1 -Address "cm4iТВОЙ_АДРЕС_СЮДА"
```

Или вручную через XMRig:

```powershell
.\xmrig.exe -a rx/0 -o cgnicoin.com:3333 -u cm4iТВОЙ_АДРЕС.ПК -p x
```

## Параметры

| | |
|---|---|
| Пул | `cgnicoin.com:3333` |
| Алгоритм | `rx/0` (RandomX) |
| Статистика | https://cgnicoin.com |

## Советы

- `-t 0` в XMRig = все ядра CPU (или укажи число, например `-t 4`)
- Имя после точки (`ПК`) — любое, для статистики в пуле
- Антивирус может ругаться на XMRig — добавь в исключения (официальный: [xmrig.com](https://xmrig.com/download))

## Testnet

Монеты testnet — только для тестов. Mainnet стартуют позже, дату объявим заранее.
