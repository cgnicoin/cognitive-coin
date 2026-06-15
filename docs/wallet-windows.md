# Кошелёk CGNI на Windows

Сейчас CLI под Windows (.exe) готовится. Пока два рабочих варианта.

---

## Вариант 1 — WSL (рекомендуется)

### 1. Установи WSL

PowerShell **от администратора**:

```powershell
wsl --install -d Ubuntu
```

Перезагрузи ПК. Открой **Ubuntu** из меню Пуск.

### 2. Скачай кошелёk

В окне Ubuntu:

```bash
cd ~
curl -L -o cgni-wallet.tar.gz https://github.com/cgnicoin/cognitive-coin/releases/download/v0.1.0-testnet/cgni-testnet-linux-amd64.tar.gz
mkdir -p cgni && tar xzf cgni-wallet.tar.gz -C cgni
chmod +x cgni/cgni-wallet-cli
```

### 3. Создай кошелёk

```bash
cd ~/cgni
./cgni-wallet-cli --testnet --generate-new-wallet mywallet --password 'ТВОЙ_ПАРОЛЬ' --mnemonic-language English
```

Запиши **seed-фразу (25 слов)** на бумагу. Это единственный бэкап.

Показать адрес:

```bash
./cgni-wallet-cli --testnet --wallet-file mywallet --password 'ТВОЙ_ПАРОЛЬ' --command address
```

Адрес testnet начинается с **`cm4i...`** — его вставляешь в майнер.

---

## Вариант 2 — только майнинг (адрес уже есть)

Если адрес тебе выдали или создал на другом ПК — сразу [майнинг](mining-windows.md).

---

## Важно

- Seed и пароль **никому не отправляй** (ни в чат, ни на GitHub)
- Testnet-монеты не продаются — это проверка сети
- Mainnet будет отдельно, нужен будет новый кошелёk или restore через seed
