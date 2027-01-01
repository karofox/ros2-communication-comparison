#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."

if [ -e security/basic_keystore ]; then
    echo "security/basic_keystore already exists, remove it first" >&2
    exit 1
fi

docker run --rm \
    -e ROS_DOMAIN_ID=42 \
    -v ./security:/security \
    ros2-communication-comparison \
    bash -c '
        set -e
        cd /security
        ros2 security create_keystore basic_keystore
        for enclave in /basic_publisher /basic_subscriber; do
            ros2 security create_enclave basic_keystore "$enclave"
            ros2 security create_permission basic_keystore "$enclave" policies/basic_communication.policy.xml
        done
        openssl smime -sign -text \
            -in governance/governance.origin-authentication.xml \
            -out basic_keystore/enclaves/governance.origin-authentication.p7s \
            -signer basic_keystore/public/permissions_ca.cert.pem \
            -inkey basic_keystore/private/permissions_ca.key.pem
    '
