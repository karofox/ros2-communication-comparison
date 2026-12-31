# ros2-communication-comparison
Tools and scenarios for ROS2 communication comparison

## Generating the keys

To use security options provided by ROS2, generate a keystore and the enclaves in the `src` directory.

```sh
cd ~/ws/src/communication_comparison/src
export ROS_DOMAIN_ID=42
ros2 security create_keystore basic_keystore
ros2 security create_enclave basic_keystore /basic_publisher
ros2 security create_enclave basic_keystore /basic_subscriber
```

## Running the nodes manually

Inside the devcontainer, run each node in a separate terminal:

```sh
ros2 run basic_communication talker --ros-args --enclave /basic_publisher 
ros2 run basic_communication listener --ros-args --enclave /basic_subscriber 
```

## Running the scenarios

Each scenario starts a talker, a listener, an attacker and a sniffer that records the traffic. The attacker tries to subscribe to the `chatter` topic about 10 seconds after its container starts.

Run the commands from the repository root. Build the image first:

```sh
docker compose build
```

Let a scenario run for about 30 seconds, then stop it with `Ctrl+C`.

| Scenario | SROS2 on talker and listener | Attacker | Can the attacker read messages? |
|---|---|---|---|
| `default` | off | no security | yes |
| `secure` | on | no security | no |
| `foreign-ca` | on | certificate from an untrusted CA | no |

The `secure` and `foreign-ca` scenarios require the keystore described in [Generating the keys](#generating-the-keys).

### `default`: unauthorized subscription

ROS2 runs without security. Any node in the same DDS domain can discover the talker and read its messages.

```sh
docker compose up
```

### `secure`: attacker without credentials

The talker and the listener use SROS2 in the `Enforce` mode. The attacker has no keys, so it cannot authenticate or read the topic.

```sh
docker compose -f docker-compose.yml -f docker-compose.secure.yml up
```

### `foreign-ca`: attacker with an untrusted certificate

The attacker creates its own CA and uses it to issue a certificate for `/basic_subscriber`, the name of the legitimate listener. Authentication fails because the talker and the listener do not trust that CA.

```sh
docker compose -f docker-compose.yml -f docker-compose.secure.yml -f docker-compose.foreign-ca.yml up
```

## Captures

The traffic is saved to `captures/<scenario>_<date>.pcap`, with the time in UTC. `captures/latest.pcap` points to the most recent capture. Open the files in Wireshark and use the `rtps` display filter.

