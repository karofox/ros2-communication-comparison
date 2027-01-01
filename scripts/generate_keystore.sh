#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."

if [[ -e security/basic_keystore ]]; then
    echo "Error: security/basic_keystore already exists, remove it first" >&2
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
            ros2 security create_enclave basic_keystore "${enclave}"
            ros2 security create_permission basic_keystore "${enclave}" policies/basic_communication.policy.xml
        done
        for governance in origin-authentication sign-only; do
            openssl smime -sign -text \
                -in "governance/governance.${governance}.xml" \
                -out "basic_keystore/enclaves/governance.${governance}.p7s" \
                -signer basic_keystore/public/permissions_ca.cert.pem \
                -inkey basic_keystore/private/permissions_ca.key.pem
        done
    '
