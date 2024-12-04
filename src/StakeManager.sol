// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.13;
import {UUPSUpgradeable} from "@openzeppelin/contracts-upgradeable/proxy/utils/UUPSUpgradeable.sol";
import {Initializable} from "@openzeppelin/contracts-upgradeable/proxy/utils/Initializable.sol";
import {IERC20Upgradeable} from "./Interface/IERC20Upgradeable.sol";
import {OwnableUpgradeable} from "@openzeppelin/contracts-upgradeable/access/OwnableUpgradeable.sol";
import {OwnableUpgradeable} from "@openzeppelin/contracts-upgradeable/access/OwnableUpgradeable.sol";
import {PausableUpgradeable} from "@openzeppelin/contracts-upgradeable/security/PausableUpgradeable.sol";
import {ReentrancyGuardUpgradeable} from "@openzeppelin/contracts-upgradeable/security/ReentrancyGuardUpgradeable.sol";
import {IKernalStakerGateway} from "./Interface/IKernalStakerGateway.sol";
import {ISXToken} from "./Interface/ISXToken.sol";
contract StakeManager is
    Initializable,
    UUPSUpgradeable,
    OwnableUpgradeable,
    PausableUpgradeable,
    ReentrancyGuardUpgradeable
{
    //--------------------------------------------------------------------------------------
    //---------------------------------  STATE-VARIABLES  ----------------------------------
    //--------------------------------------------------------------------------------------
    IKernalStakerGateway public stakerGateway;
    mapping(address => address) public assetToSXToken;
    string private referallId;

    //--------------------------------------------------------------------------------------
    //---------------------------------  ERRORS  ------------------------------------------
    //--------------------------------------------------------------------------------------
    error NotStakingToken(address asset);

    //--------------------------------------------------------------------------------------
    //---------------------------------  EVENTS  -----------------------------------------
    //--------------------------------------------------------------------------------------
    event StakeManagerPaused();
    event StakeManagerUnpaused();
    event TokensRescued(
        address indexed token,
        uint256 amount,
        address indexed receiver
    );
    event StakeManagerSet(address stakerGateway);
    event SXTokenSet(address asset, address sxtoken);
    event Unstaked(
        address indexed asset,
        uint256 amount,
        address indexed receiver
    );
    event Staked(
        address indexed asset,
        uint256 amount,
        address indexed receiver
    );

    /// @custom:oz-upgrades-unsafe-allow constructor
    constructor() {
        _disableInitializers();
    }

    //--------------------------------------------------------------------------------------
    //---------------------------------  INITIALIZER  -------------------------------------
    //--------------------------------------------------------------------------------------
    function initialize(address _stakerGateway, string memory _referallId) public initializer {
        __UUPSUpgradeable_init();
        __Ownable_init();
        __Pausable_init();
        stakerGateway = IKernalStakerGateway(_stakerGateway);
        referallId = _referallId;
    }

    //--------------------------------------------------------------------------------------
    //---------------------------------  UPGRADE  -----------------------------------------
    //--------------------------------------------------------------------------------------
    function _authorizeUpgrade(
        address newImplementation
    ) internal override onlyOwner {}

    //--------------------------------------------------------------------------------------
    //---------------------------------  OWNER FUNCTIONS  ------------------------------
    function pause() public onlyOwner {
        _pause();
        emit StakeManagerPaused();
    }

    function unpause() public onlyOwner {
        _unpause();
        emit StakeManagerUnpaused();
    }

    //--------------------------------------------------------------------------------------
    //---------------------------------  PUBLIC FUNCTIONS  ------------------------------
    //--------------------------------------------------------------------------------------

    /// @notice Set the staker gateway
    /// @param _stakerGateway The address of the staker gateway
    function setStakerGateway(address _stakerGateway) public onlyOwner {
        stakerGateway = IKernalStakerGateway(_stakerGateway);
        emit StakeManagerSet(_stakerGateway);
    }

    /// @notice Set the SXToken for an asset
    /// @param asset The address of the asset
    /// @param sxtoken The address of the SXToken
    function setSXToken(address asset, address sxtoken) public onlyOwner {
        assetToSXToken[asset] = sxtoken;
        emit SXTokenSet(asset, sxtoken);
    }

    /// @notice Stake an asset
    /// @param asset The address of the asset
    /// @param amount The amount of the asset to stake
    function stake(
        address asset,
        uint256 amount
    ) external whenNotPaused {
        address sxtoken = assetToSXToken[asset];
        if (sxtoken == address(0)) {
            revert NotStakingToken(asset);
        }
        IERC20Upgradeable(asset).transferFrom(msg.sender, address(this), amount);
        IERC20Upgradeable(asset).approve(address(stakerGateway), amount);
        stakerGateway.stake(asset, amount, referallId);
        ISXToken(sxtoken).mint(msg.sender, amount);
        emit Staked(asset, amount, msg.sender);
    }

    /// @notice Unstake an asset
    /// @param asset The address of the asset
    /// @param amount The amount of the asset to unstake
    /// @param receiver The address of the receiver
    function unstake(
        address asset,
        uint256 amount,
        address receiver
    ) external whenNotPaused {
        address sxtoken = assetToSXToken[asset];
        if (sxtoken == address(0)) {
            revert NotStakingToken(asset);
        }
        ISXToken(sxtoken).burn(msg.sender, amount);
        stakerGateway.unstake(asset, amount, referallId);
        IERC20Upgradeable(asset).transfer(receiver, amount);
        emit Unstaked(asset, amount, receiver);
    }

    function rescueTokens(
        address token,
        uint256 amount,
        address receiver
    ) external onlyOwner {
        IERC20Upgradeable(token).transfer(receiver, amount);
        emit TokensRescued(token, amount, receiver);
    }
}
