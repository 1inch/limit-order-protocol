// SPDX-License-Identifier: MIT

pragma solidity ^0.8.0 || 0.9.0;

import { IOrderMixin } from "./IOrderMixin.sol";

/**
 * @title IOrderRegistrator
 * @dev The interface defines the structure of the order registrator contract.
 * The registrator is responsible for registering orders and emitting an event when an order is registered.
 */
interface IOrderRegistrator {

    /**
     * @notice Error thrown when an order is already registered.
     * @param orderHash The hash of the order.
     */
    error OrderAlreadyRegistered(bytes32 orderHash);
    /**
     * @notice Emitted when an order is registered.
     * @param order The order that was registered.
     * @param extension The extension data associated with the order.
     * @param signature The signature of the order.
     */
    event OrderRegistered(IOrderMixin.Order order, bytes extension, bytes signature);

    /**
     * @notice Registers an order.
     * @param order The order to be registered.
     * @param extension The extension data associated with the order.
     * @param signature The signature of the order.
     */
    function registerOrder(IOrderMixin.Order calldata order, bytes calldata extension, bytes calldata signature) external;

    /**
     * @notice Returns the time an order was first registered, or zero when it never was.
     * @param orderHash The hash of the order.
     * @return timestamp The block timestamp of the first registration.
     */
    function announcedAt(bytes32 orderHash) external view returns (uint256 timestamp);
}
