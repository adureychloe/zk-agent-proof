const hre = require("hardhat");

async function main() {
  console.log("🔐 Deploying ZK-Agent-Proof...\n");

  const [deployer] = await hre.ethers.getSigners();
  console.log("Deployer:", deployer.address);

  const balance = await hre.ethers.provider.getBalance(deployer.address);
  console.log("Balance:", hre.ethers.formatEther(balance), "ETH\n");

  // Deploy ZKAgentProof
  console.log("📦 Deploying ZKAgentProof...");
  const ZKAgentProof = await hre.ethers.getContractFactory("ZKAgentProof");
  const zkProof = await ZKAgentProof.deploy(deployer.address);
  await zkProof.waitForDeployment();
  const zkProofAddress = await zkProof.getAddress();
  console.log("   ✅ ZKAgentProof:", zkProofAddress);

  // Add compliance rule
  console.log("\n🧪 Adding Compliance Rule...");
  const tx = await zkProof.addRule(
    "max_amount",
    hre.ethers.AbiCoder.defaultAbiCoder().encode(
      ["uint256"],
      [hre.ethers.parseEther("1")]
    )
  );
  await tx.wait();
  console.log("   ✅ Rule added");

  // Update compliance root
  console.log("\n🌳 Updating Compliance Root...");
  const root = hre.ethers.id("compliance-root");
  await zkProof.updateComplianceRoot(root);
  console.log("   ✅ Root updated");

  console.log("\n✅ Deployment Complete!\n");
  console.log("---");
  console.log("ZKAgentProof:", zkProofAddress);
  console.log("---");
}

main()
  .then(() => process.exit(0))
  .catch((error) => {
    console.error(error);
    process.exit(1);
  });
