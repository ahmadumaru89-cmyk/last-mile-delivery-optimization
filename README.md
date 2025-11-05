# Last-Mile Delivery Optimization

A Clarity smart contract designed for last-mile delivery companies to coordinate complex logistics operations. The system handles delivery scheduling with priority levels, intelligent driver assignments, route optimization with sequenced stops, and automated customer notifications.

Drivers can be assigned to deliveries dynamically with estimated arrival times tracked on-chain. The route optimization feature accepts sequences of up to 10 delivery stops, perfect for efficient daily route planning. Customer communication is built into the contract, allowing automated notifications as deliveries progress through different status stages.

This implementation uses composite map keys to link drivers with their assigned deliveries, ensuring data integrity across the platform. Status validation prevents invalid state transitions, while optional fields accommodate the workflow from scheduling through completion.
