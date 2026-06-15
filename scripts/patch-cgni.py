#!/usr/bin/env python3
"""Apply CGNI branding/network patch to Monero source on VPS."""
from pathlib import Path
import re
import sys

COIN_CORE = Path("/opt/cgni/coin-core")

NETWORK_ID_MAIN = "0x43, 0x47, 0x4e, 0x49, 0x4d, 0x4e, 0x30, 0x31, 0x43, 0x47, 0x4e, 0x49, 0x00, 0x01, 0x02, 0x03"
NETWORK_ID_TEST = "0x43, 0x47, 0x4e, 0x49, 0x54, 0x53, 0x54, 0x30, 0x31, 0x43, 0x47, 0x4e, 0x49, 0x00, 0x01, 0x04"
GENESIS_NONCE_TEST = 1606152026  # CGNI testnet — unique, not Monero
DEFAULT_SEED_NODE = "127.0.0.1:29777"  # set CGNI_SEED_NODE env when patching on server
MONERO_TESTNET_BLOCK = """    boost::uuids::uuid const NETWORK_ID = { {
        0x12 ,0x30, 0xF1, 0x71 , 0x61, 0x04 , 0x41, 0x61, 0x17, 0x31, 0x00, 0x82, 0x16, 0xA1, 0xA1, 0x11
      } }; // Bender's daydream
    std::string const GENESIS_TX = "013c01ff0001ffffffffffff03029b2e4c0281c0b02e7c53291a94d1d0cbff8883f8024f5142ee494ffbbd08807121017767aafcde9be00dcfd098715ebcf7f410daebc582fda69d24a28e9d0bc890d1";
    uint32_t const GENESIS_NONCE = 10001;"""


def patch_config():
    p = COIN_CORE / "src/cryptonote_config.h"
    text = p.read_text(encoding="utf-8")
    text = re.sub(
        r'#define CRYPTONOTE_NAME\s+"bitmonero"',
        '#define CRYPTONOTE_NAME                         "cgni"',
        text,
        count=1,
    )

    # Mainnet ports & prefixes (cg1-style: 484811)
    text = re.sub(
        r"uint64_t const CRYPTONOTE_PUBLIC_ADDRESS_BASE58_PREFIX = 18;",
        "uint64_t const CRYPTONOTE_PUBLIC_ADDRESS_BASE58_PREFIX = 484811;",
        text,
        count=1,
    )
    text = re.sub(
        r"uint64_t const CRYPTONOTE_PUBLIC_INTEGRATED_ADDRESS_BASE58_PREFIX = 19;",
        "uint64_t const CRYPTONOTE_PUBLIC_INTEGRATED_ADDRESS_BASE58_PREFIX = 484812;",
        text,
        count=1,
    )
    text = re.sub(
        r"uint64_t const CRYPTONOTE_PUBLIC_SUBADDRESS_BASE58_PREFIX = 42;",
        "uint64_t const CRYPTONOTE_PUBLIC_SUBADDRESS_BASE58_PREFIX = 484813;",
        text,
        count=1,
    )
    text = re.sub(
        r"uint16_t const P2P_DEFAULT_PORT = 18080;",
        "uint16_t const P2P_DEFAULT_PORT = 19777;",
        text,
        count=1,
    )
    text = re.sub(
        r"uint16_t const RPC_DEFAULT_PORT = 18081;",
        "uint16_t const RPC_DEFAULT_PORT = 19778;",
        text,
        count=1,
    )
    text = re.sub(
        r"uint16_t const ZMQ_RPC_DEFAULT_PORT = 18082;",
        "uint16_t const ZMQ_RPC_DEFAULT_PORT = 19779;",
        text,
        count=1,
    )
    text = re.sub(
        r"boost::uuids::uuid const NETWORK_ID = \{ \{\n      0x12 ,0x30, 0xF1, 0x71 , 0x61, 0x04 , 0x41, 0x61, 0x17, 0x31, 0x00, 0x82, 0x16, 0xA1, 0xA1, 0x10\n    \} \}; // Bender's nightmare",
        f"boost::uuids::uuid const NETWORK_ID = {{ {{\n      {NETWORK_ID_MAIN}\n    }} }}; // CGNI mainnet",
        text,
        count=1,
    )

    # Testnet namespace
    text = re.sub(
        r"namespace testnet\n  \{\n    uint64_t const CRYPTONOTE_PUBLIC_ADDRESS_BASE58_PREFIX = 53;",
        "namespace testnet\n  {\n    uint64_t const CRYPTONOTE_PUBLIC_ADDRESS_BASE58_PREFIX = 484821;",
        text,
        count=1,
    )
    text = re.sub(
        r"namespace testnet\n  \{\n    uint64_t const CRYPTONOTE_PUBLIC_ADDRESS_BASE58_PREFIX = 484821;\n    uint64_t const CRYPTONOTE_PUBLIC_INTEGRATED_ADDRESS_BASE58_PREFIX = 54;",
        "namespace testnet\n  {\n    uint64_t const CRYPTONOTE_PUBLIC_ADDRESS_BASE58_PREFIX = 484821;\n    uint64_t const CRYPTONOTE_PUBLIC_INTEGRATED_ADDRESS_BASE58_PREFIX = 484822;",
        text,
        count=1,
    )
    text = re.sub(
        r"uint64_t const CRYPTONOTE_PUBLIC_SUBADDRESS_BASE58_PREFIX = 63;\n    uint16_t const P2P_DEFAULT_PORT = 28080;",
        "uint64_t const CRYPTONOTE_PUBLIC_SUBADDRESS_BASE58_PREFIX = 484823;\n    uint16_t const P2P_DEFAULT_PORT = 29777;",
        text,
        count=1,
    )
    text = re.sub(
        r"uint16_t const RPC_DEFAULT_PORT = 28081;\n    uint16_t const ZMQ_RPC_DEFAULT_PORT = 28082;",
        "uint16_t const RPC_DEFAULT_PORT = 29778;\n    uint16_t const ZMQ_RPC_DEFAULT_PORT = 29779;",
        text,
        count=1,
    )

    if MONERO_TESTNET_BLOCK in text:
        text = text.replace(
            MONERO_TESTNET_BLOCK,
            f"""    boost::uuids::uuid const NETWORK_ID = {{ {{
        {NETWORK_ID_TEST}
      }} }}; // CGNI testnet
    std::string const GENESIS_TX = "013c01ff0001ffffffffffff03029b2e4c0281c0b02e7c53291a94d1d0cbff8883f8024f5142ee494ffbbd08807121017767aafcde9be00dcfd098715ebcf7f410daebc582fda69d24a28e9d0bc890d1";
    uint32_t const GENESIS_NONCE = {GENESIS_NONCE_TEST};""",
        )
    else:
        # Re-apply safe replace if already partially patched
        text = re.sub(
            r"(namespace testnet[\s\S]*?uint32_t const GENESIS_NONCE = )\d+;",
            rf"\g<1>{GENESIS_NONCE_TEST};",
            text,
            count=1,
        )
        text = re.sub(
            r"(namespace testnet[\s\S]*?boost::uuids::uuid const NETWORK_ID = \{ \{)[\s\S]*?(\} \}; // CGNI testnet)",
            rf"\g<1>\n        {NETWORK_ID_TEST}\n      \g<2>",
            text,
            count=1,
        )

    p.write_text(text, encoding="utf-8")
    print("patched", p)


def patch_checkpoints():
    p = COIN_CORE / "src/checkpoints/checkpoints.cpp"
    text = p.read_text(encoding="utf-8")
    text = re.sub(
        r"if \(nettype == TESTNET\)\s*\{[\s\S]*?return true;\s*\}",
        """if (nettype == TESTNET)
    {
      // CGNI testnet — fresh chain; genesis checkpoint added after first run if needed
      return true;
    }""",
        text,
        count=1,
    )
    # Disable MoneroPulse DNS checkpoints (keep chain independent)
    text = text.replace(
        "if (!tools::dns_utils::load_txt_records_from_dns(records, nettype == TESTNET ? testnet_dns_urls : nettype == STAGENET ? stagenet_dns_urls : dns_urls))\n      return true; // why true ?",
        "if (true) // CGNI: no MoneroPulse DNS checkpoints\n      return true;",
    )
    p.write_text(text, encoding="utf-8")
    print("patched", p)


def patch_mainnet_checkpoints():
    p = COIN_CORE / "src/checkpoints/checkpoints.cpp"
    text = p.read_text(encoding="utf-8")
    # Remove mainnet monero checkpoints — only genesis for fresh chain later
    marker = "ADD_CHECKPOINT2(1, \"771fbcd656ec1464d3a02ead5e18644030007a0fc664c0a964d30922821a8148\""
    if marker in text:
        start = text.find("ADD_CHECKPOINT2(1, \"771fbcd656ec1464d3a02ead5e18644030007a0fc664c0a964d30922821a8148\"")
        end = text.rfind("return true;", start)
        # Keep only genesis for mainnet - find ADD_CHECKPOINT2(1 after testnet/stagenet blocks
        pass  # mainnet not used yet on testnet phase


def patch_seed_nodes():
    import os
    seed = os.environ.get("CGNI_SEED_NODE", DEFAULT_SEED_NODE)
    p = COIN_CORE / "src/p2p/net_node.h"
    text = p.read_text(encoding="utf-8")
    old = (
        'const std::vector<std::string> m_seed_nodes_list =\n'
        '    { "seeds.moneroseeds.se"\n'
        '    , "seeds.moneroseeds.ae.org"\n'
        '    , "seeds.moneroseeds.ch"\n'
        '    , "seeds.moneroseeds.li"\n'
        "    };"
    )
    new = (
        'const std::vector<std::string> m_seed_nodes_list =\n'
        f'    {{ "{seed}"\n'
        "    };"
    )
    if old in text:
        text = text.replace(old, new)
        p.write_text(text, encoding="utf-8")
        print("patched", p)


def main():
    if not COIN_CORE.exists():
        print("coin-core missing", file=sys.stderr)
        return 1
    patch_config()
    patch_checkpoints()
    patch_seed_nodes()
    print("CGNI patch OK")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
