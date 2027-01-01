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

Each scenario starts a talker, a listener, an attacker and a sniffer that records the traffic. Build the image first:

```sh
docker compose build
```

Then choose a scenario and a variant:

```sh
./scripts/run_scenario.sh <scenario> [variant]
```

Let it run for about 30 seconds, then stop it with `Ctrl+C`. Without a variant, the script uses `default`, which runs without SROS2. All other variants use SROS2 on the talker and the listener, and require the keystore described in [Generating the keys](#generating-the-keys).

To run only the talker, the listener and the sniffer, use `docker compose up`.

### `unauthorized-subscription`

The attacker subscribes to the `chatter` topic and tries to read the messages.

| Variant | Attacker | Can the attacker read messages? |
|---|---|---|
| `default` | no credentials | yes |
| `secure` | no credentials | no |
| `foreign-ca` | certificate for `/basic_subscriber` issued by an untrusted CA | no |

```sh
./scripts/run_scenario.sh unauthorized-subscription
./scripts/run_scenario.sh unauthorized-subscription secure
./scripts/run_scenario.sh unauthorized-subscription foreign-ca
```

## Captures

The traffic is saved to `captures/<scenario>/<scenario>_<variant>_<date>.pcap`, with the time in UTC. `captures/latest.pcap` points to the most recent capture. Open the files in Wireshark and use the `rtps` display filter.
