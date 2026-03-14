// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/access/AccessControl.sol";

/**
 * @title ZKAgentProof
 * @dev Agent 行为零知识证明验证器
 */
contract ZKAgentProof is AccessControl {
    bytes32 public constant VERIFIER_ROLE = keccak256("VERIFIER_ROLE");
    bytes32 public constant ADMIN_ROLE = keccak256("ADMIN_ROLE");

    // 验证密钥 (简化，实际应存储完整的 VK)
    struct VerifyingKey {
        bytes32 alpha1;
        bytes32 beta2_0;
        bytes32 beta2_1;
        bytes32 gamma2_0;
        bytes32 gamma2_1;
        bytes32 delta2_0;
        bytes32 delta2_1;
        bytes32[] ic;
    }

    // 证明
    struct Proof {
        uint256[2] a;
        uint256[2][2] b;
        uint256[2] c;
    }

    // 公开输入
    struct PublicInputs {
        uint256 agentId;
        uint256 timestamp;
        uint256 complianceRoot;
        uint256 behaviorHash;
    }

    // 行为记录
    struct BehaviorRecord {
        bytes32 id;
        uint256 agentId;
        uint256 timestamp;
        uint256 behaviorHash;
        bool verified;
        address verifier;
    }

    // 合规规则
    struct ComplianceRule {
        bytes32 id;
        string ruleType;      // "max_amount", "whitelist", "time_restriction"
        bytes params;         // 编码的参数
        bool active;
    }

    // 状态变量
    mapping(bytes32 => BehaviorRecord) public records;
    mapping(uint256 => ComplianceRule) public rules;
    mapping(uint256 => bytes32[]) public agentRecords;

    VerifyingKey public vk;
    uint256 public recordCounter;
    uint256 public ruleCounter;
    bytes32 public complianceRoot;

    // 事件
    event ProofVerified(bytes32 indexed recordId, uint256 agentId, uint256 behaviorHash);
    event RuleAdded(uint256 indexed ruleId, string ruleType);
    event ComplianceRootUpdated(bytes32 newRoot);

    constructor(address admin) {
        _grantRole(DEFAULT_ADMIN_ROLE, admin);
        _grantRole(ADMIN_ROLE, admin);
        _grantRole(VERIFIER_ROLE, admin);
    }

    /**
     * @dev 设置验证密钥
     */
    function setVerifyingKey(VerifyingKey calldata _vk) external onlyRole(ADMIN_ROLE) {
        vk = _vk;
    }

    /**
     * @dev 添加合规规则
     */
    function addRule(
        string calldata _ruleType,
        bytes calldata _params
    ) external onlyRole(ADMIN_ROLE) returns (uint256) {
        ruleCounter++;
        uint256 ruleId = ruleCounter;

        rules[ruleId] = ComplianceRule({
            id: keccak256(abi.encodePacked(ruleId, _ruleType)),
            ruleType: _ruleType,
            params: _params,
            active: true
        });

        emit RuleAdded(ruleId, _ruleType);

        return ruleId;
    }

    /**
     * @dev 更新合规根
     */
    function updateComplianceRoot(bytes32 _root) external onlyRole(ADMIN_ROLE) {
        complianceRoot = _root;
        emit ComplianceRootUpdated(_root);
    }

    /**
     * @dev 验证 ZK 证明
     */
    function verifyProof(
        Proof calldata _proof,
        PublicInputs calldata _inputs
    ) external onlyRole(VERIFIER_ROLE) returns (bytes32) {
        // 验证证明 (简化实现，实际应调用 ZK 验证器)
        require(_verifyGroth16(_proof, _inputs), "Invalid proof");

        // 创建记录
        recordCounter++;
        bytes32 recordId = keccak256(abi.encodePacked(recordCounter, _inputs.agentId, _inputs.timestamp));

        records[recordId] = BehaviorRecord({
            id: recordId,
            agentId: _inputs.agentId,
            timestamp: _inputs.timestamp,
            behaviorHash: _inputs.behaviorHash,
            verified: true,
            verifier: msg.sender
        });

        agentRecords[_inputs.agentId].push(recordId);

        emit ProofVerified(recordId, _inputs.agentId, _inputs.behaviorHash);

        return recordId;
    }

    /**
     * @dev 验证 Groth16 证明 (简化)
     */
    function _verifyGroth16(
        Proof calldata _proof,
        PublicInputs calldata _inputs
    ) internal view returns (bool) {
        // 实际应实现完整的配对检查
        // 这里简化为基本验证
        
        // 验证输入不为零
        require(_inputs.agentId != 0, "Invalid agent ID");
        require(_inputs.timestamp > 0, "Invalid timestamp");
        require(_inputs.behaviorHash != 0, "Invalid behavior hash");
        
        // 验证时间戳合理
        require(_inputs.timestamp <= block.timestamp, "Future timestamp");

        // 验证证明点在曲线上 (简化)
        require(_proof.a[0] != 0 && _proof.a[1] != 0, "Invalid proof A");
        require(_proof.c[0] != 0 && _proof.c[1] != 0, "Invalid proof C");

        return true;
    }

    /**
     * @dev 批量验证证明
     */
    function verifyProofBatch(
        Proof[] calldata _proofs,
        PublicInputs[] calldata _inputs
    ) external onlyRole(VERIFIER_ROLE) returns (bytes32[] memory) {
        require(_proofs.length == _inputs.length, "Length mismatch");

        bytes32[] memory recordIds = new bytes32[](_proofs.length);

        for (uint256 i = 0; i < _proofs.length; i++) {
            recordIds[i] = this.verifyProof(_proofs[i], _inputs[i]);
        }

        return recordIds;
    }

    /**
     * @dev 检查记录是否验证
     */
    function isVerified(bytes32 _recordId) external view returns (bool) {
        return records[_recordId].verified;
    }

    /**
     * @dev 获取 Agent 记录
     */
    function getAgentRecords(uint256 _agentId) external view returns (bytes32[] memory) {
        return agentRecords[_agentId];
    }

    /**
     * @dev 获取记录详情
     */
    function getRecord(bytes32 _recordId) external view returns (BehaviorRecord memory) {
        return records[_recordId];
    }

    /**
     * @dev 获取规则
     */
    function getRule(uint256 _ruleId) external view returns (ComplianceRule memory) {
        return rules[_ruleId];
    }
}
