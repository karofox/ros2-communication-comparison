# ros2-communication-comparison
Tools and scenarios for ROS2 communication comparison

## Generating the keys

The secured variants require a keystore. Build the image, then generate it from the repository root:

```sh
docker compose build
./scripts/generate_keystore.sh
```

The script creates `security/basic_keystore` with two enclaves. Their permissions come from `security/policies/basic_communication.policy.xml`: `/basic_publisher` can only publish to `chatter`, and `/basic_subscriber` can only subscribe to it.

## Running the nodes manually

Inside the devcontainer, run each node in a separate terminal:

```sh
ros2 run basic_communication talker --ros-args --enclave /basic_publisher
ros2 run basic_communication listener --ros-args --enclave /basic_subscriber
```

The `talker` executable runs the `basic_publisher` node, and the `listener` executable runs the `basic_subscriber` node. Each node has an enclave with the same name.

## Running the scenarios

Each scenario starts a talker, a listener and a sniffer that records the traffic. The `unauthorized-subscription` and `unauthorized-publication` scenarios also start an attacker.

Build the image first:

```sh
docker compose build
```

Then choose a scenario and a variant:

```sh
./scripts/run_scenario.sh -s <scenario> [-v <variant>] [-t [seconds]]
```

Without a variant, the script uses `default`, which runs without SROS2. All other variants use SROS2 on the talker and the listener, and require the keystore described in [Generating the keys](#generating-the-keys).

With `-t`, the scenario stops automatically after the given number of seconds (30 if no value is given). Without it, stop the scenario with `Ctrl+C`. Use `--help` to see all options.

To run only the talker, the listener and the sniffer, use `docker compose up`.

### `unauthorized-subscription`

The attacker subscribes to the `chatter` topic and tries to read the messages.

| Variant | Attacker | Can the attacker read messages? |
|---|---|---|
| `default` | no credentials | yes |
| `secure` | no credentials | no |
| `foreign-ca` | certificate for `/basic_subscriber` issued by an untrusted CA | no |

```sh
./scripts/run_scenario.sh -s unauthorized-subscription
./scripts/run_scenario.sh -s unauthorized-subscription -v secure
./scripts/run_scenario.sh -s unauthorized-subscription -v foreign-ca
```

### `unauthorized-publication`

The attacker publishes `Message from attacker` to the `chatter` topic.

| Variant | Attacker | Does the listener receive the attacker's messages? |
|---|---|---|
| `default` | no credentials | yes |
| `secure` | no credentials | no |
| `foreign-ca` | certificate for `/basic_publisher` issued by an untrusted CA | no |
| `no-publish-permission` | valid `/basic_subscriber` credentials, no permission to publish | no |

```sh
./scripts/run_scenario.sh -s unauthorized-publication
./scripts/run_scenario.sh -s unauthorized-publication -v secure
./scripts/run_scenario.sh -s unauthorized-publication -v foreign-ca
./scripts/run_scenario.sh -s unauthorized-publication -v no-publish-permission
```

### `tampering`

Shows how messages are protected against modification and impersonation of the sender. There is no attacker. Two listeners are used to show the authentication codes of separate receivers.

| Variant | Message authentication code (MAC) |
|---|---|
| `default` | none |
| `secure` | one common MAC, with a key shared by all receivers |
| `origin-authentication` | common MAC and a separate MAC for each receiver |

```sh
./scripts/run_scenario.sh -s tampering
./scripts/run_scenario.sh -s tampering -v secure
./scripts/run_scenario.sh -s tampering -v origin-authentication
```

### `unauthorized-data-access`

Shows whether the message content can be read from captured traffic. There is no attacker, because the sniffer already has access to the network.

| Variant | Protection | Is the content readable in the capture? |
|---|---|---|
| `default` | none | yes |
| `secure` | authentication and encryption | no |
| `sign-only` | authentication without encryption | yes |

```sh
./scripts/run_scenario.sh -s unauthorized-data-access
./scripts/run_scenario.sh -s unauthorized-data-access -v secure
./scripts/run_scenario.sh -s unauthorized-data-access -v sign-only
```

Count the readable messages in the latest capture:

```sh
grep -a -o "Hello, world! [0-9]*" captures/latest.pcap | wc -l
```

## Captures

Each run saves two files in `captures/<scenario>/`, with the time in UTC:

- `<scenario>_<variant>_<date>.pcap`: the recorded traffic. Open it in Wireshark and use the `rtps` display filter.
- `<scenario>_<variant>_<date>.log`: the output of all containers.

`captures/latest.pcap` points to the most recent capture.
