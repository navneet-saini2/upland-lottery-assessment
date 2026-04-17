// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract Lottery {
    struct Bet {
        address player;
        uint256 amount;
        uint256 blockNumber;
        bool claimed;
    }

    mapping(uint256 => Bet) public bets;
    uint256 public betCount;

    uint256 public constant MIN_BET = 0.01 ether;

    // place bet
    function placeBet() external payable {
        require(msg.value >= MIN_BET, "Not enough ETH");

        bets[betCount] = Bet({
            player: msg.sender,
            amount: msg.value,
            blockNumber: block.number,
            claimed: false
        });

        betCount++;
    }

    // resolve bet
    function resolveBet(uint256 betId) external {
        Bet storage bet = bets[betId];

        require(!bet.claimed, "Already claimed");

        // ensure blockhash is available
        require(block.number > bet.blockNumber, "Wait 1 block");

        bytes32 hash = blockhash(bet.blockNumber + 1);
        require(hash != bytes32(0), "Blockhash expired");

        uint256 random = uint256(hash);

        // simple win condition
        if (random % 2 == 0) {
            uint256 reward = bet.amount * 2;
            bet.claimed = true;

            (bool success, ) = bet.player.call{value: reward}("");
            require(success, "Transfer failed");
        } else {
            bet.claimed = true;
        }
    }

    // allow contract to receive ETH
    receive() external payable {}
}
