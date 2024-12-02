// SPDX-License-Identifier: MIT
pragma solidity ^0.8.13;

interface IKernalStakerGateway {
    /**
     * @notice Function to help user stake on Kernal.
     * @param asset The asset to stake.
     * @param amount The amount to stake.
     * @param referralId The referralId for the referrer.
     */
    function stake(address asset, uint256 amount, string calldata referralId) external payable;

    /**
     * @notice Function to help user unstake from Kernal.
     * @param asset The asset to unstake.
     * @param amount The amount to unstake.
     * @param referralId The referralId for the referrer.
     */
    function unstake(address asset, uint256 amount, string calldata referralId) external;
}
