
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import "src/MultiSig.sol";

contract MultiSigFactory{
    address[] multiSigAddress;
    MultiSig[] multiSigContract;

    function createMultiSigFacClone(address _owner,
        uint _quorum,
        uint _totalSigners,
        address[] memory _validSigners) external {
        
        MultiSig multisig = new MultiSig(_owner, _quorum,_totalSigners, _validSigners);
        multiSigAddress.push(address(multisig));
        multiSigContract.push(multisig);
    }
}