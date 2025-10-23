# 🪂 Meech Token Airdrop (Merkle Airdrop)

A fully on-chain Merkle-based airdrop built and deployed on **zkSync Sepolia** using **Foundry**.  
This project includes both the **MeechToken** ERC20 contract and the **MerkleAirdrop** smart contract.

---

## 🧱 Contracts

- **MeechToken.sol** — ERC20 token with minting support.  
- **MerkleAirdrop.sol** — Handles airdrop claims verified via Merkle proofs + ECDSA signature validation.

---

## ⚙️ Tools Used

- **Foundry** (Forge & Cast)  
- **zksync-cli**  
- **Solidity 0.8.28**  
- **zkSolc 1.5.15**  
- **zkSync Sepolia Testnet**

---

## 🚀 Deployment Steps (My Actual Flow)

Here’s exactly how I ran everything in terminal 👇🏽

```bash
# Deploy MeechToken
forge create src/MeechToken.sol:MeechToken \
  --rpc-url ${SEPOLIA_RPC_URL} \
  --account raffletest \
  --legacy \
  --broadcast \
  --zksync

# Output:
# Deployed to: 0x3bEe43F23acA9c82165AF3493f6f0ae8695F7d06
export TOKEN_ADDRESS=0x3bEe43F23acA9c82165AF3493f6f0ae8695F7d06


# Generate Input for Merkle Tree
forge script script/GenerateInput.s.sol

# Create Merkle Tree and Proofs
forge script script/MakeMerkle.s.sol


# Deploy Merkle Airdrop contract
forge create src/MerkleAirdrop.sol:MerkleAirdrop \
  --constructor-args 0xaa5d581231e596618465a56aa0f5870ba6e20785fe436d5bfb82b08662ccc7c4 ${TOKEN_ADDRESS} \
  --rpc-url https://sepolia.era.zksync.dev \
  --account raffletest \
  --legacy \
  --broadcast \
  --zksync

# Output:
# Deployed to: 0xf453AbAe2f9A0b8cBFE4a750A681352118920484
export AIRDROP_ADDRESS=0xf453AbAe2f9A0b8cBFE4a750A681352118920484
```

---

## 💰 Testing Mint, Transfer, and Claim

```bash
# Mint tokens to deployer
cast send ${TOKEN_ADDRESS} "mint(address,uint256)" 0xA42A256181Bf55193C7fe932047F9D45133ABF12 100000000000000000000 \
  --account raffletest --rpc-url https://sepolia.era.zksync.dev

# Transfer tokens to the airdrop contract
cast send ${TOKEN_ADDRESS} "transfer(address,uint256)" ${AIRDROP_ADDRESS} 100000000000000000000 \
  --account raffletest --rpc-url https://sepolia.era.zksync.dev
```

---

## 🔏 Signature and Proof Generation

```bash
# Generate message hash
cast call ${AIRDROP_ADDRESS} "getMessageHash(address,uint256)" 0xef1dfC0D1ff53B01dD771170dA60602c55b9F2c9 25000000000000000000 \
  --rpc-url https://sepolia.era.zksync.dev

# Sign hash (from authorized signer)
cast wallet sign --no-hash 0xf5ecf4bce67f8b1e85ef36e20f7efc11a9fa7ba6302d748f6bcccbf790d34558 --account raffletest2

# Split signature
forge script script/SplitSignature.s.sol:SplitSignature
```

Set signature variables:
```bash
export V=27
export R=0xa4fcb096e472b5a1ecb859264b3570ec82915eb767a4ea70023a1f3e9651f99c
export S=0x23257b560930faffed289a62d40d1462ab70628c6a9fbc86dace59e2e89278ea
```

---

## 🧾 Claim Function Call

```bash
cast send ${AIRDROP_ADDRESS} "claim(address,uint256,bytes32[],uint8,bytes32,bytes32)" \
  0xef1dfC0D1ff53B01dD771170dA60602c55b9F2c9 \
  25000000000000000000 \
  "[0x4fd31fee0e75780cd67704fbc43caee70fddcaa43631e2e1bc9fb233fada2394,0x81f0e530b56872b6fc3e10f8873804230663f8407e21cef901b8aeb06a25e5e2]" \
  ${V} ${R} ${S} \
  --account raffletest \
  --rpc-url https://sepolia.era.zksync.dev
```

---

## 🧩 Notes

- If your proof fails with `MerkleAirdrop__InvalidProof`, it means your **root** doesn’t match your **output.json**.
- Fix: regenerate inputs + outputs using the same addresses and token values before retrying claim.

```bash
forge script script/GenerateInput.s.sol
forge script script/MakeMerkle.s.sol
```

- Then re-deploy the contract with the **new root**.

---

## 📂 Example Input File

```json
{
  "types": ["address", "uint"],
  "count": 4,
  "values": {
    "0": { "0": "0x6CA6d1e2D5347Bfab1d91e883F1915560e09129D", "1": "25000000000000000000" },
    "1": { "0": "0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266", "1": "25000000000000000000" },
    "2": { "0": "0xef1dfC0D1ff53B01dD771170dA60602c55b9F2c9", "1": "25000000000000000000" },
    "3": { "0": "0xf6dBa02C01AF48Cf926579F77C9f874Ca640D91D", "1": "25000000000000000000" }
  }
}
```

---

## 📂 Example Output File

```json
[
  {
    "inputs": ["0x6CA6d1e2D5347Bfab1d91e883F1915560e09129D","25000000000000000000"],
    "proof": ["0x0fd7c981d39bece61f7499702bf59b3114a90e66b51ba2c53abdf7b62986c00a","0x431b05fa2a631165dccea5dcca968b697c0ba5c743918eb6484f6f2388c3dab7"],
    "root": "0x9b16f4461a5a7140dec853753856a9710632f7754be4574a680d151503e01bd2",
    "leaf": "0xd1445c931158119b00449ffcac3c947d028c0c359c34a6646d95962b3b55c6ad"
  },
  {
    "inputs": ["0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266","25000000000000000000"],
    "proof": ["0xd1445c931158119b00449ffcac3c947d028c0c359c34a6646d95962b3b55c6ad","0x431b05fa2a631165dccea5dcca968b697c0ba5c743918eb6484f6f2388c3dab7"],
    "root": "0x9b16f4461a5a7140dec853753856a9710632f7754be4574a680d151503e01bd2",
    "leaf": "0x0fd7c981d39bece61f7499702bf59b3114a90e66b51ba2c53abdf7b62986c00a"
  },
  {
    "inputs": ["0xef1dfC0D1ff53B01dD771170dA60602c55b9F2c9","25000000000000000000"],
    "proof": ["0x4fd31fee0e75780cd67704fbc43caee70fddcaa43631e2e1bc9fb233fada2394","0x81f0e530b56872b6fc3e10f8873804230663f8407e21cef901b8aeb06a25e5e2"],
    "root": "0x9b16f4461a5a7140dec853753856a9710632f7754be4574a680d151503e01bd2",
    "leaf": "0x1df6975dce01747bc0d35346cc3e2fdbd94c97d8ed743ff1ffc28647d2f3c7b6"
  },
  {
    "inputs": ["0xf6dBa02C01AF48Cf926579F77C9f874Ca640D91D","25000000000000000000"],
    "proof": ["0x1df6975dce01747bc0d35346cc3e2fdbd94c97d8ed743ff1ffc28647d2f3c7b6","0x81f0e530b56872b6fc3e10f8873804230663f8407e21cef901b8aeb06a25e5e2"],
    "root": "0x9b16f4461a5a7140dec853753856a9710632f7754be4574a680d151503e01bd2",
    "leaf": "0x4fd31fee0e75780cd67704fbc43caee70fddcaa43631e2e1bc9fb233fada2394"
  }
]
```

---

## 📹 References

- [zkSync Docs](https://zksync.io/docs)  
- [Foundry Book](https://book.getfoundry.sh)  
- [Ethereum Merkle Tree Guide](https://ethereum.org/en/developers/tutorials/merkle-proofs-for-offchain-data/)

---

## 🧠 Final Tip

If you ever regenerate your Merkle proofs, always:
1. Replace the **root hash** in your deploy command.  
2. Re-deploy your airdrop contract.  
3. Claim again using the **new proof + root pair**.

Otherwise your proofs will always revert.

