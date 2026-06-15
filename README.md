# CGNI (Cognitive)

CPU-монета на RandomX. Fair launch: ноль premine, ноль dev fee.

Майнишь обычным процессором — как Monero, только своя сеть и свои правила.

## Параметры

| | |
|---|---|
| Тикер | CGNI |
| Алгоритм | RandomX |
| Макс. supply | 21 000 000 |
| Награда за блок | 50 CGNI (до halving) |
| Время блока | ~2 мин |
| Halving | каждые 210 000 блоков |
| Premine | 0 |

Подробнее — [PARAMETERS.md](PARAMETERS.md).

## Testnet

Testnet открыт. Пул: **https://cgnicoin.com** · Stratum: `cgnicoin.com:3333`

| | |
|---|---|
| Кошелёk (Windows) | [docs/wallet-windows.md](docs/wallet-windows.md) |
| Майнинг (Windows) | [docs/mining-windows.md](docs/mining-windows.md) |
| Бинарники Linux | [Releases](https://github.com/cgnicoin/cognitive-coin/releases) |

## Сборка из исходников

Форк Monero v0.18.x + патч CGNI. На Ubuntu:

```bash
git clone https://github.com/monero-project/monero.git coin-core
cd coin-core && git checkout v0.18.5.0
python3 ../scripts/patch-cgni.py   # из этого репо
bash ../scripts/build-coin-core.sh
```

Порты testnet: P2P **29777**, RPC **29778**. Mainnet: P2P **19777**, RPC **19778**.

## Статус

- Testnet — открыт
- Пул — [cgnicoin.com](https://cgnicoin.com)
- Mainnet — дата будет объявлена заранее

## Лицензия

Код coin-core — BSD-3 (наследие Monero). Остальное — MIT, если не указано иное.
