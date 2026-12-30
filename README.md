# ros2-communication-comparison
Tools and scenarios for ROS2 communication comparison

## Generating the keys

To use security options provided by ROS2, generate a keystore and the enclaves in the `src` directory.

```sh
export ROS_DOMAIN_ID=42
~/ws/src/communication_comparison/src$ ros2 security create_keystore basic_keystore
~/ws/src/communication_comparison/src$ ros2 security create_enclave basic_keystore /basic_publisher
~/ws/src/communication_comparison/src$ ros2 security create_enclave basic_keystore /basic_subscriber
```

## Running the example

```sh
ros2 run basic_communication talker --ros-args --enclave /basic_publisher 
ros2 run basic_communication listener --ros-args --enclave /basic_subscriber 
```

