// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract TipJar {
    address payable public owner;

    struct Tip {
        address sender;
        uint256 amount;
        string message;
        uint256 timestamp;
    }

    Tip[] private tips;

    event NewTip(address indexed sender, uint256 amount, string message, uint256 timestamp);
    event Withdraw(address indexed owner, uint256 amount);

    constructor() {
        owner = payable(msg.sender);
    }

    function sendTip(string memory _message) public payable {
        require(msg.value > 0, "Send ETH");

        tips.push(Tip({ sender: msg.sender, amount: msg.value, message: _message, timestamp: block.timestamp }));

        emit NewTip(msg.sender, msg.value, _message, block.timestamp);
    }

    function getTips() public view returns (Tip[] memory) {
        return tips;
    }

    function getBalance() public view returns (uint256) {
        return address(this).balance;
    }

    function withdraw() public {
        require(msg.sender == owner, "Not owner");

        uint256 balance = address(this).balance;
        require(balance > 0, "No funds");

        (bool success, ) = owner.call{ value: balance }("");
        require(success, "Transfer failed");

        emit Withdraw(owner, balance);
    }
}
