
# About 
The methods used to make this smart contract safe, gas optimized etc are documented here.

# Smart Contract Layout
// Layout of Contract:
// license
// version
// imports
// errors
// interfaces, libraries, contracts
// Type declarations
// State variables
// Events
// Modifiers
// Functions

// Layout of Functions:
// constructor
// receive function (if exists)
// fallback function (if exists)
// external
// public
// internal
// private
// internal & private view & pure functions
// external & public view & pure functions


# Methods
1. For entranceFee, you should set it to `contstant` and `immutable` which reduces gas costs significantly. However, this means you can't change it.
2. To reduce gas fees for storing strings, you can use custom errors. Using require is more expensive than custom errors. Ln.13
3. Always emit an event whenever you update a storage variable.
4. Use `forge --debug <testName>` to debug at an Opcode level.  

# Warning
Always deploy on  local chain like anvil first before running on a testnet or Sepolia 