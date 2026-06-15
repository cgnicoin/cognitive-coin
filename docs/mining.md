# Майнинг CGNI

## 1. Кошелёk

Скачай `cgni-wallet-cli` из [Releases](https://github.com/kalmarovkalmar0-lgtm/cognitive-coin/releases) (или собери сам — см. README).

Testnet:

```bash
./cgni-wallet-cli --testnet
# create — запиши seed на бумагу, никому не показывай
# address — это твой адрес для выплат
```

## 2. Пул (проще всего)

Адрес пула и seed node — в описании последнего Release или в Issues (раздел testnet).

```bash
./xmrig -a rx/0 -o POOL_HOST:3333 -u ТВОЙ_АДРЕС.имя_рига -p x
```

Windows: [XMRig](https://github.com/xmrig/xmrig/releases), тот же `-a rx/0`.

## 3. Solo

Нужна своя нода (`cgnid --testnet`), синхронизация с seed node, потом:

```bash
./cgnid --testnet --start-mining ТВОЙ_АДРЕС --mining-threads N
```

Или XMRig на localhost RPC — для продвинутых.

## 4. Что ожидать

- Награда за блок на testnet такая же по правилам (50 CGNI), но монеты testnet не имеют цены
- Mainnet — отдельная сеть, отдельный старт
