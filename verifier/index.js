const { ethers } = require('ethers');
const snarkjs = require('snarkjs');
const { buildPoseidon } = require('circomlibjs');

/**
 * ZK Proof Generator
 * 生成 Agent 行为零知识证明
 */
class ZKProofGenerator {
    constructor(config) {
        this.provider = new ethers.JsonRpcProvider(config.rpcUrl);
        this.wallet = new ethers.Wallet(config.privateKey, this.provider);
        this.contract = new ethers.Contract(
            config.contractAddress,
            this.getABI(),
            this.wallet
        );
        this.poseidon = null;
        this.wasmPath = config.wasmPath;
        this.zkeyPath = config.zkeyPath;
    }

    /**
     * 初始化 Poseidon
     */
    async init() {
        this.poseidon = await buildPoseidon();
    }

    /**
     * 生成行为哈希
     */
    async hashBehavior(agentId, timestamp, behaviorData, salt) {
        const inputs = [
            agentId,
            timestamp,
            ...behaviorData,
            salt
        ];
        const hash = this.poseidon(inputs);
        return BigInt(this.poseidon.F.toString(hash));
    }

    /**
     * 生成证明
     */
    async generateProof(agentId, behaviorData, complianceRule) {
        if (!this.poseidon) await this.init();

        const timestamp = Math.floor(Date.now() / 1000);
        const salt = BigInt(ethers.hexlify(ethers.randomBytes(32)));

        // 计算行为哈希
        const behaviorHash = await this.hashBehavior(
            agentId,
            timestamp,
            behaviorData,
            salt
        );

        // 准备电路输入
        const circuitInput = {
            agentId: agentId.toString(),
            timestamp: timestamp,
            complianceRoot: complianceRule.root.toString(),
            behaviorHash: behaviorHash.toString(),
            behaviorData: behaviorData.map(b => b.toString()),
            complianceRule: [
                complianceRule.maxAmount.toString(),
                complianceRule.ruleType,
                complianceRule.params.toString()
            ],
            compliancePath: complianceRule.path || 0,
            salt: salt.toString()
        };

        console.log('\n🔐 Generating ZK Proof...');
        console.log('   Agent ID:', agentId.toString());
        console.log('   Behavior Hash:', behaviorHash.toString());

        // 生成证明 (实际使用 snarkjs)
        // const { proof, publicSignals } = await snarkjs.groth16.fullProve(
        //     circuitInput,
        //     this.wasmPath,
        //     this.zkeyPath
        // );

        // 模拟证明
        const proof = this.simulateProof();
        const publicSignals = [
            agentId,
            timestamp,
            complianceRule.root,
            behaviorHash
        ];

        return {
            proof,
            publicSignals,
            behaviorHash
        };
    }

    /**
     * 模拟证明 (实际应使用 snarkjs)
     */
    simulateProof() {
        return {
            a: [
                BigInt('0x' + '1'.repeat(64)),
                BigInt('0x' + '2'.repeat(64))
            ],
            b: [
                [
                    BigInt('0x' + '3'.repeat(64)),
                    BigInt('0x' + '4'.repeat(64))
                ],
                [
                    BigInt('0x' + '5'.repeat(64)),
                    BigInt('0x' + '6'.repeat(64))
                ]
            ],
            c: [
                BigInt('0x' + '7'.repeat(64)),
                BigInt('0x' + '8'.repeat(64))
            ]
        };
    }

    /**
     * 验证证明
     */
    async verifyProof(proof, publicSignals) {
        console.log('\n🔍 Verifying ZK Proof...');

        // 调用合约验证
        const tx = await this.contract.verifyProof(
            {
                a: [proof.a[0], proof.a[1]],
                b: [[proof.b[0][0], proof.b[0][1]], [proof.b[1][0], proof.b[1][1]]],
                c: [proof.c[0], proof.c[1]]
            },
            {
                agentId: publicSignals[0],
                timestamp: publicSignals[1],
                complianceRoot: publicSignals[2],
                behaviorHash: publicSignals[3]
            }
        );

        const receipt = await tx.wait();

        // 解析事件
        const event = receipt.logs.find(log => {
            try {
                const parsed = this.contract.interface.parseLog(log);
                return parsed.name === 'ProofVerified';
            } catch {
                return false;
            }
        });

        if (event) {
            const parsed = this.contract.interface.parseLog(event);
            console.log('   ✅ Proof verified');
            console.log('   Record ID:', parsed.args.recordId);
            return parsed.args.recordId;
        }

        return null;
    }

    /**
     * 证明行为合规
     */
    async proveCompliance(agentId, action, amount, maxAmount) {
        // 行为数据: [actionType, amount, recipient, dataHash, 0]
        const behaviorData = [
            BigInt(action),
            BigInt(amount),
            BigInt(0),  // recipient (简化)
            BigInt(ethers.id('data')),
            BigInt(0)
        ];

        // 合规规则
        const complianceRule = {
            root: BigInt(ethers.id('compliance-root')),
            maxAmount: BigInt(maxAmount),
            ruleType: BigInt(1),
            params: BigInt(0),
            path: BigInt(0)
        };

        // 生成证明
        const { proof, publicSignals, behaviorHash } = await this.generateProof(
            agentId,
            behaviorData,
            complianceRule
        );

        // 验证证明
        const recordId = await this.verifyProof(proof, publicSignals);

        return {
            recordId,
            behaviorHash,
            verified: recordId !== null
        };
    }

    /**
     * 获取 Agent 验证记录
     */
    async getAgentRecords(agentId) {
        return await this.contract.getAgentRecords(agentId);
    }

    /**
     * 检查记录是否验证
     */
    async isVerified(recordId) {
        return await this.contract.isVerified(recordId);
    }

    /**
     * 获取 ABI
     */
    getABI() {
        return [
            "function verifyProof(tuple(uint256[2] a, uint256[2][2] b, uint256[2] c), tuple(uint256 agentId, uint256 timestamp, uint256 complianceRoot, uint256 behaviorHash)) returns (bytes32)",
            "function getAgentRecords(uint256) view returns (bytes32[])",
            "function isVerified(bytes32) view returns (bool)",
            "event ProofVerified(bytes32 indexed recordId, uint256 agentId, uint256 behaviorHash)"
        ];
    }
}

module.exports = { ZKProofGenerator };
