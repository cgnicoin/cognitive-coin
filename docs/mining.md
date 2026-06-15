# Майнинг CGNI (testnet)

## Пул

| | |
|---|---|
| **Stratum** | `cgnicoin.com:3333` |
| **Статистика** | https://cgnicoin.com |
| **Алгоритм** | RandomX (`rx/0`) |

```bash
./xmrig -a rx/0 -o cgnicoin.com:3333 -u ТВОЙ_АДРЕС.риг -p x
```

Windows: [XMRig](https://github.com/xmrig/xmrig/releases) — те же параметры.

## Кошелёk

Скачай `cgni-wallet-cli` из **Releases** (или собери — README).

```bash
./cgni-wallet-cli --testnet
# create → seed на бумагу, никому не показывай
```

## Solo

Нужна своя нода (`cgnid --testnet`) и sync с seed. Seed: `seed.cgnicoin.com:29777` (если поднят) или см. Release.

```bash
./cgnid --testnet --start-mining ТВОЙ_АДРЕС --mining-threads N
```

## Testnet

Монеты testnet не имеют цены. Mainnet — отдельный старт, дата заранее.
