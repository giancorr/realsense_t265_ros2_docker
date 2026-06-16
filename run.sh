#!/bin/bash

# Stop on errors
set -e

echo "========================================="
echo "Starting the Realsense T265 container..."
echo "NOTE: Make sure the camera is connected via USB!"
echo "========================================="

# Run the docker container
# --rm removes the container when exited
# -it runs in interactive mode
# --privileged and -v /dev:/dev allow the container to access the physical USB ports
# --network host allows the container to easily talk to your existing ROS 2 setup
docker run -it --rm \
    --privileged \
    -v /dev:/dev \
    -e DISPLAY=$DISPLAY \
    -v /tmp/.X11-unix:/tmp/.X11-unix \
    -e QT_X11_NO_MITSHM=1 \
    --network host \
    realsense_t265_humble bash
