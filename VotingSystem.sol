//  SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract SimpleVoting  {

    struct Voter {
        uint voterId;
        string name;
        bool hasVoted;
    }
    
    struct Candidate {
        uint candidateId;
        string name;
        uint voteCount;
    }

    struct Block {
        uint index;
        string data;
        bytes32 previousHash;
        bytes32 hash;
        uint timestamp;
    }

    address public admin;
    mapping(uint => Voter) public voters;
    mapping(uint => Candidate) public candidate;

    uint public voterCount;
    uint public candidateCount;

    Block[] public blockchain;

    constructor() {
        admin = msg.sender;
        createGenesisBlock();
    }

    modifier onlyAdmin() {
        require(msg.sender == admin, "Only admin allowed");_;
    }

    //BLOCKCHAIN

    function createGenesisBlock() internal {
        blockchain.push(Block({
            index: 0,
            data: "GenesisBlock",
            previousHash: 0x0,
            hash: keccak256(abi.encodePacked("GenesisBlock")),
            timestamp: block.timestamp
        }));

    }    

        function addBlock(string memory _data) internal {
            Block memory prevBlock = blockchain[blockchain.length - 1];
            bytes32 newHash = keccak256(
                abi.encodePacked(_data, prevBlock.hash, block.timestamp)
            );
            blockchain.push(Block({
                index: blockchain.length,
                data: _data,
                previousHash: prevBlock.hash,
                hash: newHash,
                timestamp: block.timestamp
            }));
        }

        // PRINT BLOCKCHAIN (Replacement)
        function getBlock(uint _index) public view returns (
            uint,
            string memory,
            bytes32,
            bytes32,
            uint
        ){
            Block memory b = blockchain[_index];
            return (b.index, b.data, b.previousHash, b.hash, b.timestamp);
        }

        function getBlockchainLength() public view returns (uint) {
            return blockchain.length;
        }

        // ADMIN
        function addCandidate(string memory _name) public onlyAdmin {
            candidateCount++;
            candidate[candidateCount] = Candidate(candidateCount, _name, 0);

            addBlock(string(abi.encodePacked("Added Candidate: ", _name)));
        }

        function addVoter(string memory _name) public onlyAdmin {
            voterCount++;
            voters[voterCount] = Voter(voterCount, _name, false);

            addBlock(string(abi.encodePacked("Added Voter: ", _name)));
        }

        // VOTING
        function castVote(uint _voterId, uint _candidate) public {
            require(_voterId > 0 && _voterId <= voterCount, "Invalid candidate");
            require(_candidate > 0 && _candidate <= candidateCount, "Invalid candidate");
            require(!voters[_voterId].hasVoted, "Already voted");

            voters[_voterId].hasVoted = true;
            candidate[_candidate].voteCount++;

            addBlock("Vote Casted");
        }

        //VALIDATION
        function validationChain() public view returns (bool) {
            for (uint i = 1; i < blockchain.length; i++) {
                Block memory current = blockchain[i];
                Block memory previous = blockchain[i -  1];

                if (current.previousHash != previous.hash) {
                    return false;
                }

                bytes32 recalculatedHash = keccak256(
                    abi.encodePacked(current.data, current.previousHash, current.timestamp)
                );

                if (current.hash != recalculatedHash) {
                    return false;
                }
            }
            return true;
        }
    }

