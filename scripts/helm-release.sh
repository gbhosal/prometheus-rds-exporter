#!/bin/bash

# Build and release helm chart if the version does not already exist in GHCR

set -euo pipefail

CHART_NAME=$1
CHART_DIRECTORY=$2
RELEASE_VERSION=$3
OCI_REGISTRY=$4

usage() {
    echo "Usage: $0 <chart_name> <chart_directory> <release_version> <oci_registry>"
    echo "Example: $0 prometheus-rds-exporter-chart configs/helm 0.18.2 ghcr.io/gbhosal"
    exit 1
}

check_parameters() {
    if [ -z "${CHART_NAME}" ]; then
        echo "ERROR: Chart name must be specified"
        usage
    fi

    if [ -z "${CHART_DIRECTORY}" ]; then
        echo "ERROR: Chart directory must be specified"
        usage
    fi

    if [ -z "${RELEASE_VERSION}" ]; then
        echo "ERROR: Release version must be specified"
        usage
    fi

    if [ -z "${OCI_REGISTRY}" ]; then
        echo "ERROR: OCI registry must be specified"
        usage
    fi
}

check_version_exists() {
    if helm show chart "oci://${OCI_REGISTRY}/${CHART_NAME}" --version "${RELEASE_VERSION}" >/dev/null 2>&1; then
        echo "Release ${RELEASE_VERSION} already exists in ${OCI_REGISTRY}"
        exit 0
    fi
}

build() {
    helm package "${CHART_DIRECTORY}" --app-version "${RELEASE_VERSION}" --version "${RELEASE_VERSION}"
}

publish() {
    helm push "${CHART_NAME}-${RELEASE_VERSION}.tgz" "oci://${OCI_REGISTRY}"
}

check_parameters
check_version_exists

set -x

build
publish
