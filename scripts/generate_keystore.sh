#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."

if [ -e src/basic_keystore ]; then
    echo "src/basic_keystore already exists, remove it first" >&2
    exit 1
fi

docker run --rm \
    -e ROS_DOMAIN_ID=42 \
    -v ./src:/src \
    -v ./security/policies:/policies:ro \
    -v ./security/governance:/governance:ro \
    ros2-communication-comparison \
    bash -c '
        set -e
        ros2 security create_keystore /src/basic_keystore
        for enclave in /basic_publisher /basic_subscriber; do
            ros2 security create_enclave /src/basic_keystore "$enclave"
            ros2 security create_permission /src/basic_keystore "$enclave" /policies/basic_communication.policy.xml
        done
        openssl smime -sign -text \
            -in /governance/governance.origin-authentication.xml \
            -out /src/basic_keystore/enclaves/governance.origin-authentication.p7s \
            -signer /src/basic_keystore/public/permissions_ca.cert.pem \
            -inkey /src/basic_keystore/private/permissions_ca.key.pem
    '
