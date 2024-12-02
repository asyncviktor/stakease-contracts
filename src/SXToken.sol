// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.13;
import {UUPSUpgradeable} from "@openzeppelin/contracts-upgradeable/proxy/utils/UUPSUpgradeable.sol";
import {Initializable} from "@openzeppelin/contracts-upgradeable/proxy/utils/Initializable.sol";
import { ERC20Upgradeable} from "@openzeppelin/contracts-upgradeable/token/ERC20/ERC20Upgradeable.sol";
import {OwnableUpgradeable} from "@openzeppelin/contracts-upgradeable/access/OwnableUpgradeable.sol";

contract SXToken is Initializable,ERC20Upgradeable,OwnableUpgradeable,UUPSUpgradeable{
    address public stakeManager;
      constructor() { 
        _disableInitializers();
    }

     function initialize(string memory _name, string memory _symbol, address _stakeManager) external initializer {
        __ERC20_init(_name, _symbol);
        __Ownable_init();
        stakeManager = _stakeManager;
    }

    function _authorizeUpgrade(address newImplementation) internal override onlyOwner {}
   

    function setStakeManager(address _stakeManager) external onlyOwner {
        stakeManager = _stakeManager;
    }
 
    function mint(address to, uint256 amount) external onlyStakeManager{
        _mint(to, amount);
    }

    function burn(address from, uint256 amount) external onlyStakeManager{
        _burn(from, amount);
    }


    modifier onlyStakeManager() {
        require(msg.sender == stakeManager, "Only stake manager can call this function");
        _;
    }
}
