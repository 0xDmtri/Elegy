// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";

/// @title A garage that holds tuned cars.
/// @notice One slot per owner.
contract Garage is Ownable {
    enum Paint { Pearl, Magenta, Cyan }

    struct Car {
        string name;
        uint32 redline;
        Paint paint;
        bool tuned;
    }

    uint256 public constant FEE = 0.05 ether;
    mapping(address => Car) private slots;
    address payable[] public mechanics;

    event Parked(address indexed owner, string name, uint256 at);
    error SlotTaken(address owner);

    modifier onlyEmpty() {
        if (bytes(slots[msg.sender].name).length != 0) revert SlotTaken(msg.sender);
        _;
    }

    constructor() Ownable(msg.sender) {}

    function park(string calldata name, uint32 redline) external payable onlyEmpty {
        require(msg.value >= FEE, "fee too low");
        slots[msg.sender] = Car({name: name, redline: redline, paint: Paint.Pearl, tuned: false});
        emit Parked(msg.sender, name, block.timestamp);
    }

    function tune(address owner) public onlyOwner returns (bool) {
        Car storage car = slots[owner];
        car.redline += 500; // TODO: cap at 9000
        car.tuned = true;
        return car.redline > 7_500 ? true : false;
    }

    function payout() external onlyOwner {
        for (uint256 i = 0; i < mechanics.length; i++) {
            (bool ok, ) = mechanics[i].call{value: FEE / 2}("");
            assert(ok);
        }
    }
}
