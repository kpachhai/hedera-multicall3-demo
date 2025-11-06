// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import "forge-std/Script.sol";
import {IMulticall3} from "../src/IMulticall3.sol";

contract UseMulticall is Script {
    // Canonical Multicall3 address used across many chains
    address constant CANONICAL_MULTICALL3 =
        0xcA11bde05977b3631167028862bE2a173976CA11;

    function run() external {
        // Resolve Multicall3 address from env or canonical
        address mc = _resolveMulticall3();

        // Require code to exist at the resolved address
        if (mc.code.length == 0) {
            revert("Multicall3 not found at resolved address");
        }

        IMulticall3 multicall = IMulticall3(mc);

        // Simple read-only convenience calls
        uint256 chainId = multicall.getChainId();
        uint256 blockNumber = multicall.getBlockNumber();
        uint256 timestamp = multicall.getCurrentBlockTimestamp();

        console2.log("Multicall3 address:", mc);
        console2.log("Chain ID:", chainId);
        console2.log("Current block number:", blockNumber);
        console2.log("Current block timestamp:", timestamp);

        // Resolve which address's balance to read
        address who = _resolveWho();
        console2.log("Balance target:", who);

        IMulticall3.Call3[] memory calls = new IMulticall3.Call3[](2);
        calls[0] = IMulticall3.Call3({
            target: mc,
            allowFailure: true,
            callData: abi.encodeWithSelector(
                IMulticall3.getEthBalance.selector,
                who
            )
        });
        calls[1] = IMulticall3.Call3({
            target: mc,
            allowFailure: true,
            callData: abi.encodeWithSelector(
                IMulticall3.getBlockNumber.selector
            )
        });

        IMulticall3.Result[] memory results = multicall.aggregate3{value: 0}(
            calls
        );

        // Decode and print results
        if (results[0].success) {
            uint256 bal = abi.decode(results[0].returnData, (uint256));
            console2.log("Balance (weibars):", bal);
            uint256 hbarWhole = bal / 10 ** 10; // 1 tinybar = 10^10 weibars
            console2.log("Balance (tinybars):", hbarWhole);
        } else {
            console2.log("Balance call failed");
        }

        if (results[1].success) {
            uint256 bn = abi.decode(results[1].returnData, (uint256));
            console2.log("Block number via aggregate3:", bn);
        } else {
            console2.log("Block number aggregate call failed");
        }
    }

    function _resolveMulticall3() internal view returns (address mc) {
        address envAddr = _tryEnvAddress("MULTICALL3_ADDRESS");
        mc = envAddr != address(0) ? envAddr : CANONICAL_MULTICALL3;
        console2.log("Resolved Multicall3 address:", mc);
    }

    function _resolveWho() internal view returns (address who) {
        // Derive from HEDERA_PRIVATE_KEY
        try vm.envBytes32("HEDERA_PRIVATE_KEY") returns (bytes32 pk) {
            address derived = vm.addr(uint256(pk));
            if (derived != address(0)) return derived;
        } catch {}
        return msg.sender;
    }

    function _tryEnvAddress(
        string memory key
    ) internal view returns (address v) {
        try vm.envAddress(key) returns (address out) {
            return out;
        } catch {
            return address(0);
        }
    }
}
