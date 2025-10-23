// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {MerkleAirdrop, IERC20} from "../src/MerkleAirdrop.sol";
import {Script} from "forge-std/Script.sol";
import {MeechToken} from "../src/MeechToken.sol";
import {console} from "forge-std/console.sol";

contract DeployMerkleAirdrop is Script {
    bytes32 public s_merkleRoot = 0xaa5d581231e596618465a56aa0f5870ba6e20785fe436d5bfb82b08662ccc7c4;
    // 4 users, 25 Meech tokens each
    uint256 public AMOUNT_TO_TRANSFER = 4 * (25 * 1e18);

    // Deploy the airdrop contract and meech token contract
    function deployMerkleAirdrop() public returns (MerkleAirdrop, MeechToken) {
        vm.startBroadcast();
        MeechToken meechToken = new MeechToken();
        MerkleAirdrop airdrop = new MerkleAirdrop(s_merkleRoot, IERC20(meechToken));
        // Send Meech tokens -> Merkle Air Drop contract
        meechToken.mint(meechToken.owner(), AMOUNT_TO_TRANSFER);
        IERC20(meechToken).transfer(address(airdrop), AMOUNT_TO_TRANSFER);
        vm.stopBroadcast();
        return (airdrop, meechToken);
    }

    function run() external returns (MerkleAirdrop, MeechToken) {
        return deployMerkleAirdrop();
    }
}
