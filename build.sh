#!/bin/bash

# Stop on errors
set -e

# Build the docker image
docker build -t realsense_t265_humble .
