// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract MultiSig {
    address owner;
    address[] public validSigners;
    uint public numbersOfSigners;
    uint public totalSigners;
    uint public quorum;
    uint transactionId;


    struct Transaction {
        address to;
        uint ids;
        uint amount;
        string message;
        bool pending;
        uint noOfSignersTx;
    }

    Transaction public transaction;
    Transaction[] public transactions;

    constructor(
        address _owner,
        uint _quorum,
        uint _totalSigners,
        address[] memory _validSigners
    ) {
        owner = _owner;
        quorum = _quorum;
        totalSigners = _totalSigners;
        validSigners = _validSigners;
        validSigners.push(_owner);
    }

    mapping(uint => mapping(address => bool)) public hasSigned;

    function addSigners(address _addressSigners, uint _id) external {
        require(_addressSigners != address(0), "Invalid Address");

        require(
            validSigners.length < totalSigners,
            "Amount of signers reached"
        );

        if (validSigners.length < totalSigners) {
            validSigners.push(_addressSigners);
        }
    }

    function addMessage(
        uint _amount,
        string memory _message,
        address _to
    ) external {
        transactionId += 1;

        Transaction memory _transaction = Transaction(
            _to,
            transactionId,
            _amount,
            _message,
            true,
            0
        );

        //True means the transaction is pending

        transactions.push(_transaction);
    }


    function signTransaction(uint _id) external {
        bool isValidSigners = false;
        bool isValidId = false;
        for (uint i = 0; i < validSigners.length; i++) {
            if (validSigners[i] == msg.sender) {
                isValidSigners = true;
                break;
            }
        }
       
        require(isValidSigners, "Malicious Address");

        require(_id > 0 && _id < transactionId, "Transaction doesnt exist");
        require(!hasSigned[_id][msg.sender], "Has Signed before,cant sign again");
        hasSigned[_id][msg.sender] = true;
        
        Transaction storage _transaction = transactions[_id - 1];
        _transaction.noOfSignersTx += 1;
        require(_transaction.pending, "Already executed");
    
       if(_transaction.noOfSignersTx >= quorum){
            (bool result, bytes memory data) = payable(_transaction.to).call{value: _transaction.amount}("");
            _transaction.pending = true;
            require(result, "Transaction Failed");
           
       }
        else{
            _transaction.noOfSignersTx += 1;
        }



}

receive() external payable {}
}