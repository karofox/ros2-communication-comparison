# ros2-communication-comparison
Tools and scenarios for ROS2 communication comparison

## Generating the keys

To use security options provided by ROS2, generate a keystore and the enclaves in the `src` directory.

```
~/ws/src/communication_comparison/src$ ros2 security create_keystore basic_keystore
~/ws/src/communication_comparison/src$ ros2 security create_enclave basic_keystore /basic_publisher
~/ws/src/communication_comparison/src$ ros2 security create_enclave basic_keystore /basic_subscriber
```
