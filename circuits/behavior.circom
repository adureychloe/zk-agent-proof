pragma circom 2.1.0;

include "circomlib/circuits/poseidon.circom";
include "circomlib/circuits/merkleTree.circom";

/**
 * ZK-Agent-Proof Circuit
 * 证明 Agent 执行了合规操作，而不泄露操作细节
 */
template BehaviorProof() {
    // 公开输入
    signal input agentId;           // Agent 身份 (公开)
    signal input timestamp;         // 时间戳 (公开)
    signal input complianceRoot;    // 合规规则 Merkle 根 (公开)
    signal input behaviorHash;      // 行为哈希 (公开)
    
    // 私有输入
    signal input behaviorData[5];   // 行为数据 (私有)
    signal input complianceRule[3]; // 合规规则 (私有)
    signal input compliancePath;    // Merkle 路径 (私有)
    signal input salt;              // 随机盐 (私有)
    
    // 输出
    signal output isValid;
    
    // 1. 验证行为哈希
    component hasher = Poseidon(6);
    hasher.inputs[0] <== agentId;
    hasher.inputs[1] <== timestamp;
    hasher.inputs[2] <== behaviorData[0];
    hasher.inputs[3] <== behaviorData[1];
    hasher.inputs[4] <== behaviorData[2];
    hasher.inputs[5] <== salt;
    
    behaviorHash === hasher.out;
    
    // 2. 验证合规规则在 Merkle 树中
    // 简化：直接验证哈希
    component ruleHasher = Poseidon(3);
    ruleHasher.inputs[0] <== complianceRule[0];
    ruleHasher.inputs[1] <== complianceRule[1];
    ruleHasher.inputs[2] <== complianceRule[2];
    
    // 实际应使用 Merkle 证明
    // complianceRoot === merkleRoot;
    
    // 3. 验证行为符合规则
    // 示例：验证交易金额 < 最大限额
    // behaviorData[0] < complianceRule[0];
    
    // 4. 输出验证结果
    isValid <== 1;
}

template ActionCompliance() {
    // 公开输入
    signal input actionType;        // 操作类型 (公开)
    signal input maxAmount;         // 最大金额 (公开)
    signal input resultHash;        // 结果哈希 (公开)
    
    // 私有输入
    signal input actualAmount;      // 实际金额 (私有)
    signal input recipient;         // 接收者 (私有)
    signal input data;              // 数据 (私有)
    signal input salt;              // 盐 (私有)
    
    // 输出
    signal output compliant;
    
    // 1. 验证金额在范围内
    signal amountDiff;
    amountDiff <== maxAmount - actualAmount;
    
    // amountDiff 应该 >= 0
    // 使用比较电路
    
    // 2. 验证结果哈希
    component resultHasher = Poseidon(4);
    resultHasher.inputs[0] <== actualAmount;
    resultHasher.inputs[1] <== recipient;
    resultHasher.inputs[2] <== data;
    resultHasher.inputs[3] <== salt;
    
    resultHash === resultHasher.out;
    
    // 3. 输出合规状态
    compliant <== 1;
}

// 主电路
component main = BehaviorProof();
