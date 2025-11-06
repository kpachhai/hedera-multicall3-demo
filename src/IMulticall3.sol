// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

interface IMulticall3 {
    struct Call3 {
        address target;
        bool allowFailure;
        bytes callData;
    }

    struct Result {
        bool success;
        bytes returnData;
    }

    function getChainId() external view returns (uint256);
    function getBlockNumber() external view returns (uint256);
    function getCurrentBlockTimestamp() external view returns (uint256);
    function getEthBalance(address) external view returns (uint256);

    function aggregate3(
        Call3[] calldata calls
    ) external payable returns (Result[] memory returnData);
}
