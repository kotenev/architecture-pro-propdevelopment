#!/bin/bash

set -e

GREEN='\033[0;32m'
RED='\033[0;31m'
NC='\033[0m'

echo "====================================================================="
echo "   Validating that secure pods can be deployed successfully...      "
echo "====================================================================="
echo

SECURE_DIR="../secure-manifests"

if [ ! -d "$SECURE_DIR" ]; then
    echo -e "${RED}Error: Directory '$SECURE_DIR' not found.${NC}"
    exit 1
fi

for manifest in $(ls ${SECURE_DIR}/*.yaml); do
    echo "--> Applying secure manifest: $manifest"
    kubectl apply -f $manifest
    echo -e "    ${GREEN}SUCCESS: Manifest applied successfully.${NC}"
    echo
done

echo "All secure manifests have been applied. Cleaning up resources..."
echo

for manifest in $(ls ${SECURE_DIR}/*.yaml); do
    echo "--> Deleting resources from manifest: $manifest"
    kubectl delete -f $manifest --ignore-not-found=true
done

echo
echo "====================================================================="
echo -e "${GREEN}Validation successful! All secure pods were deployed and cleaned up.${NC}"
echo "====================================================================="
