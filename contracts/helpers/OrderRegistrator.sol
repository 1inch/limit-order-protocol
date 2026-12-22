// SPDX-License-Identifier: MIT

pragma solidity 0.8.30;

import { Address, AddressLib } from "@1inch/solidity-utils/contracts/libraries/AddressLib.sol";
import { EIP8141SignatureVerifier } from "@1inch/solidity-utils/contracts/mixins/EIP8141SignatureVerifier.sol";
import { IOrderMixin } from "../interfaces/IOrderMixin.sol";
import { IOrderRegistrator } from "../interfaces/IOrderRegistrator.sol";
import { OrderLib } from "../OrderLib.sol";

/**
 * @title OrderRegistrator
 */
contract OrderRegistrator is IOrderRegistrator, EIP8141SignatureVerifier {
    using AddressLib for Address;
    using OrderLib for IOrderMixin.Order;

    IOrderMixin private immutable _LIMIT_ORDER_PROTOCOL;

    /**
     * @notice See {IOrderRegistrator-announcedAt}.
     */
    mapping(bytes32 orderHash => uint256 timestamp) public announcedAt;

    constructor(IOrderMixin limitOrderProtocol) {
        _LIMIT_ORDER_PROTOCOL = limitOrderProtocol;
    }

    /**
     * @notice See {IOrderRegistrator-registerOrder}.
     */
    function registerOrder(IOrderMixin.Order calldata order, bytes calldata extension, bytes calldata signature) external {
        // Validate order
        {
            (bool valid, bytes4 validationResult) = order.isValidExtension(extension);
            if (!valid) {
                // solhint-disable-next-line no-inline-assembly
                assembly ("memory-safe") {
                    mstore(0, validationResult)
                    revert(0, 4)
                }
            }
        }

        bytes32 orderHash = _LIMIT_ORDER_PROTOCOL.hashOrder(order);

        // Validate signature
        require(_verifySignature(order.maker.get(), orderHash, signature), IOrderMixin.BadSignature());

        // Validate order has not been registered yet
        require(announcedAt[orderHash] == 0, OrderAlreadyRegistered(orderHash));

        // Register order
        announcedAt[orderHash] = block.timestamp;
        emit OrderRegistered(order, extension, signature);
    }
}
