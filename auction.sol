// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

    contract auction {
        
        // Auction variables
        address public owner;
        address public winner;
        uint256 public startingPrice;
        uint256 public floorPrice;
        uint256 public dropRate;
        uint256 public duration;
        uint256 public startTime;
        bool public sold;

        // NFT variables
        mapping(uint => address) ownerOf;
        mapping(address => uint) balanceOf;
        mapping(uint => address) tokenApprovals;
        uint tokenCounter;
        string public name;
        string public symbol;

        
        modifier onlyOwner{
            require(msg.sender == owner,"only owner can call this");
            _;
        }

        constructor(uint256 _startingPrice, uint256 _floorPrice, uint256 _dropRate, uint256 _duration) {
            owner = msg.sender;
            startingPrice = _startingPrice;
            floorPrice =_floorPrice;
            dropRate = _dropRate;
            duration = _duration;
            startTime = block.timestamp;
            name = "Dutch NFT Auction";
            symbol = "DNA";
        }

        event Transfer(address indexed from, address indexed to, uint indexed tokenId);
        event Approval(address indexed owner, address indexed approved, uint indexed tokenId);
        event AuctionEnded(address winner, uint price, uint tokenId);

        
        /// @notice you can check the current price of NFT
        /// @return the current price of the NFT
        /// @dev this function can be called by anyone
        function getCurrentPrice() public view returns (uint256) {
            require(block.timestamp < startTime + duration,"this acution is already over");
            uint timeElapsed = (block.timestamp - startTime) / 60 ;
            uint totalDrop = dropRate * timeElapsed;
            if (totalDrop > (startingPrice - floorPrice)) {
                return floorPrice;
            } else {
                return startingPrice - totalDrop;
            }
        }

    
        /// @notice buy nft at floor price
        /// @dev this function can be called by anyone
        function buy() external payable {
            uint currentPrice = getCurrentPrice();
            require(block.timestamp < startTime + duration, "auction over");
            require(sold == false, "this auction is already solded");
            require(msg.value >= currentPrice,"need to place more then current bid");
            sold = true;
            winner = msg.sender;
            uint excess = msg.value - currentPrice;
            if(excess > 0) {
                (bool ok,) = msg.sender.call{value: excess}("");
                require(ok, "refund failed");
            }
            tokenCounter++;
            uint tokenId = tokenCounter;
            ownerOf[tokenId] = msg.sender;
            balanceOf[msg.sender]++;
            emit Transfer(address(0), msg.sender, tokenId);
            emit AuctionEnded(msg.sender, currentPrice, tokenId);
        }

        
        /// @notice withdraw funds from the contract to the owner
        function withdraw() external onlyOwner {
            require(sold == true || block.timestamp >= startTime + duration, "auction still running");
            
            (bool ok,) = msg.sender.call{value: address(this).balance}("");
                require(ok, "refund failed");
        }

        
        
        /// @notice helps to convert uint into string
        /// @param value take integer as string
        /// @return a string 
        function _toString(uint value) internal pure returns(string memory) {
            if(value == 0) return "0";
            uint temp = value;
            uint digits;
            while(temp != 0) { digits++; temp /= 10; }
            bytes memory buffer = new bytes(digits);
            while(value != 0) {
                digits--;
                buffer[digits] = bytes1(uint8(48 + uint(value % 10)));
                value /= 10;
            }
        return string(buffer);
        }

        
        /// @notice Returns metadata URI for a token
        /// @param tokenId The token ID to query
        /// @return A string with the token metadata URI
        function tokenURI(uint tokenId) external view returns(string memory) {
            require(ownerOf[tokenId] != address(0), "token does not exist");
            return string(abi.encodePacked("https://0xharsh.xyz/metadata/", _toString(tokenId)));
        }






    }