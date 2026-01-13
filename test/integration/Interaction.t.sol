// Integration tests are used to test the interaction between contracts
// Staging tests are used to test the interaction between contracts on a forked (mock) mainnet/environment
// Like a testnet/mainnet fork, virtual network. It is basically some kind of pre-deploy

//SPDX-License-Identifier: MIT

pragma solidity ^0.8.19;

import {Test, console} from "forge-std/Test.sol";
import {Raffle} from "../../src/Raffle.sol";
import {DeployRaffle} from "../../script/DeployRaffle.s.sol";
import {HelperConfig} from "../../script/HelperConfig.s.sol";
import {VRFCoordinatorV2_5Mock} from "@chainlink/contracts/src/v0.8/vrf/mocks/VRFCoordinatorV2_5Mock.sol";

contract RaffleIntegrationTest is Test {
    Raffle public raffle;
    HelperConfig public helperConfig;

    uint256 entranceFee;
    uint256 interval;
    address vrfCoordinator;
    uint256 subscriptionId;

    address public PLAYER = makeAddr("player");
    uint256 public constant STARTING_USER_BALANCE = 10 ether;

    function setUp() external {
        DeployRaffle deployer = new DeployRaffle();
        (raffle, helperConfig) = deployer.deployRaffleContract();

        HelperConfig.NetworkConfig memory config = helperConfig.getConfig();
        entranceFee = config.entranceFee;
        interval = config.interval;
        vrfCoordinator = config.vrfCoordinator;
        subscriptionId = config.subscriptionId;

        vm.deal(PLAYER, STARTING_USER_BALANCE);
    }

    function testRaffleIntegratesWithVRFAndPicksWinner() public {
        // 1. Arrange: Enter the Raffle
        vm.prank(PLAYER);
        raffle.enterRaffle{value: entranceFee}();

        // 2. Act: Warp time to make Raffle "Calculated"
        vm.warp(block.timestamp + interval + 1);
        vm.roll(block.number + 1);

        // 3. Perform Upkeep (This triggers the VRF Request)
        vm.recordLogs();
        raffle.performUpkeep("");

        // Extract RequestId from logs
        bytes32 requestId = vm.getRecordedLogs()[1].topics[1];

        // 4. Fulfill Randomness (Simulate Chainlink Node)
        VRFCoordinatorV2_5Mock(vrfCoordinator).fulfillRandomWords(uint256(requestId), address(raffle));

        // 5. Assert: Check if the Raffle reset and winner got paid
        address recentWinner = raffle.getRecentWinner();

        assert(recentWinner == PLAYER);
        assert(uint256(raffle.getRaffleState()) == 0); // Should be back to OPEN (0)
        assert(address(raffle).balance == 0); // Contract should be empty
        assert(recentWinner.balance == STARTING_USER_BALANCE); // Player got their money back (minus gas)
    }
}
