# StakeOS

StakeOS is a restaking platform built on the BSC (Binance Smart Chain) that enables users to stake their assets through Kernal protocol. The platform provides a seamless staking experience with receipt tokens (SXTokens) representing staked positions.

## Features

- Stake supported assets through Kernal protocol
- Receive SXTokens as proof of stake
- Unstake assets at any time
- Upgradeable smart contracts using UUPS proxy pattern
- Built-in security with reentrancy guards and pausable functionality
- Owner-controlled emergency functions

## Smart Contracts

The platform consists of three main contracts:

### StakeManager
The core contract that handles staking and unstaking of assets. It interacts with Kernal's staking gateway and manages the minting/burning of SXTokens.

### SXToken
ERC20 tokens that represent staked positions. Each supported asset has its corresponding SXToken.

### IKernalStakerGateway
Interface for interacting with Kernal's staking protocol.

## Getting Started

### Prerequisites

- [Foundry](https://book.getfoundry.sh/getting-started/installation)
- [Git](https://git-scm.com/downloads)

### Installation

1. Clone the repository:

```bash
git clone https://github.com/StakeOS/stakeos.git
```

2. Install dependencies:

```bash
yarn install
```

### Building

Compile the contracts:
```bash
forge build
```

### Testing

Run the test suite:
```bash
forge test
```

For verbose output:
```bash
forge test -vvv
```

## Deployment

1. Create a `.env` file:
```bash
cp .env.example .env
```

2. Set your environment variables:
```
PRIVATE_KEY=your_private_key
BSC_RPC_URL=your_bsc_rpc_url
BSCSCAN_API_KEY=your_bscscan_api_key
```

3. Deploy contracts:
```bash
forge script script/Deploy.s.sol:Deploy --rpc-url $BSC_RPC_URL --broadcast --verify
```

## Contract Interaction

### Staking
1. Approve StakeManager to spend your tokens
2. Call `stake()` with:
   - Asset address
   - Amount to stake
   - Receiver address for SXTokens

### Unstaking
1. Ensure you have sufficient SXTokens
2. Call `unstake()` with:
   - Asset address
   - Amount to unstake
   - Receiver address for unstaked tokens

## Security

- Contracts use OpenZeppelin's battle-tested libraries
- Built-in pause functionality for emergency situations
- Reentrancy protection on critical functions
- Owner-only access control for sensitive operations

## License

UNLICENSED

## Contributing

1. Fork the repository
2. Create your feature branch
3. Commit your changes
4. Push to the branch
5. Open a Pull Request