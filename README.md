# ZK-Agent-Proof

> 🔐 Agent 行为零知识证明

**证明"我做了正确的事"而不泄露数据**

---

## 核心创新

| 创新点 | 说明 |
|--------|------|
| **隐私保护** | 敏感行为数据不公开 |
| **可验证性** | 验证行为合规性 |
| **零知识证明** | 使用 Groth16 证明 |
| **企业合规** | 满足监管要求 |

---

## 为什么创新

### 2026 最大痛点

- ❌ Agent 行为无法审计
- ❌ 敏感数据泄露风险
- ❌ 合规成本高

### ZK-Agent-Proof 解决

- ✅ 零知识证明技术
- ✅ 敏感数据保护
- ✅ 可验证合规
- ✅ 低成本验证

---

## 使用场景

### 1. 金融合规
```
Agent 执行交易 → 生成 ZK 证明 → 证明交易合规 → 不泄露交易细节
```

### 2. 数据处理
```
Agent 处理用户数据 → 证明符合隐私规则 → 不泄露用户数据
```

### 3. 企业审计
```
Agent 执行业务 → 证明符合公司政策 → 不泄露业务细节
```

---

## 架构

```
┌─────────────────────────────────────────────────────────────────┐
│                      Agent Behavior                             │
│                   (敏感数据，不公开)                              │
└─────────────────────────────────────────────────────────────────┘
                                │
                                ▼
┌─────────────────────────────────────────────────────────────────┐
│                    ZK Circuit (Circom)                          │
│  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐            │
│  │  Poseidon   │  │   Merkle    │  │  Compliance │            │
│  │   Hash      │  │   Proof     │  │   Check     │            │
│  └─────────────┘  └─────────────┘  └─────────────┘            │
└─────────────────────────────────────────────────────────────────┘
                                │
                                ▼
┌─────────────────────────────────────────────────────────────────┐
│                      ZK Proof                                   │
│  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐            │
│  │   Proof     │  │   Public    │  │   Private   │            │
│  │  (Groth16)  │  │   Inputs    │  │   Inputs    │            │
│  └─────────────┘  └─────────────┘  └─────────────┘            │
└─────────────────────────────────────────────────────────────────┘
                                │
                                ▼
┌─────────────────────────────────────────────────────────────────┐
│                   On-Chain Verifier                             │
│  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐            │
│  │   Verify    │  │   Record    │  │   Audit     │            │
│  │   Proof     │  │   Result    │  │   Trail     │            │
│  └─────────────┘  └─────────────┘  └─────────────┘            │
└─────────────────────────────────────────────────────────────────┘
```

---

## 使用示例

### 1. 生成证明

```javascript
const generator = new ZKProofGenerator({
    contractAddress: '0x...',
    wasmPath: './build/behavior.wasm',
    zkeyPath: './build/circuit.zkey'
});

const { proof, publicSignals } = await generator.generateProof(
    agentId,
    behaviorData,
    complianceRule
);
```

### 2. 验证证明

```javascript
const recordId = await generator.verifyProof(proof, publicSignals);
console.log('Verified:', recordId);
```

### 3. 检查验证状态

```javascript
const isVerified = await generator.isVerified(recordId);
console.log('Compliance verified:', isVerified);
```

---

## 技术栈

| 层级 | 技术 |
|------|------|
| **ZK 电路** | Circom 2.1, Poseidon 哈希 |
| **证明系统** | Groth16, snarkjs |
| **智能合约** | Solidity 0.8.20, OpenZeppelin |
| **验证器** | ethers.js, circomlibjs |

---

## 黑客松信息

| 项目 | 信息 |
|------|------|
| **赛道** | Privacy / ZK / Infrastructure |
| **创新点** | ZK + AI Agent 合规证明 |
| **痛点解决** | Agent 行为审计与隐私保护 |
| **技术栈** | Circom + Groth16 + Solidity |

---

## 快速开始

### 1. 安装

```bash
git clone https://github.com/adureychloe/zk-agent-proof.git
cd zk-agent-proof
npm install
```

### 2. 编译电路 (需要 circom)

```bash
circom circuits/behavior.circom --r1cs --wasm --sym -o build
```

### 3. 设置 (需要 Powers of Tau)

```bash
snarkjs groth16 setup build/behavior.r1cs pot.ptau circuit_0000.zkey
```

### 4. 部署合约

```bash
npx hardhat run scripts/deploy.js --network sepolia
```

---

## License

MIT
