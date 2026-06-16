FROM osrf/ros:humble-desktop

# Install basic dependencies for compiling librealsense and realsense-ros
RUN apt-get update && apt-get install -y \
    git \
    cmake \
    build-essential \
    libssl-dev \
    libusb-1.0-0-dev \
    libudev-dev \
    pkg-config \
    libgtk-3-dev \
    libglfw3-dev \
    libgl1-mesa-dev \
    libglu1-mesa-dev \
    python3-rosdep \
    python3-colcon-common-extensions \
    && rm -rf /var/lib/apt/lists/*

# Create ROS 2 workspace
WORKDIR /root/ros2_ws/src

# Clone the custom Realsense repository
RUN git clone https://github.com/Simone-DAngelo/RealsenseT265.git

# Build and install librealsense SDK 2.0
WORKDIR /root/ros2_ws/src/RealsenseT265/librealsense/build
RUN cmake -DCMAKE_BUILD_TYPE=Release -DBUILD_EXAMPLES=false -DBUILD_GRAPHICAL_EXAMPLES=false -DCMAKE_INSTALL_PREFIX=/usr/local .. && \
    make -j$(nproc) && \
    make install

# Install udev rules for the camera
RUN cp ../config/99-realsense-libusb.rules /etc/udev/rules.d/ || true

# Install ROS 2 dependencies
WORKDIR /root/ros2_ws
RUN rosdep init || true
RUN rosdep update
RUN apt-get update && rosdep install -i --from-path src --rosdistro humble -y --skip-keys "librealsense2 catkin"

RUN touch /root/ros2_ws/src/RealsenseT265/librealsense/COLCON_IGNORE
# Build the ROS 2 realsense package
RUN /bin/bash -c "source /opt/ros/humble/setup.bash && colcon build --cmake-args -DCMAKE_BUILD_TYPE=Release -Drealsense2_DIR=/usr/local/lib/cmake/realsense2"

# Create an entrypoint to automatically source the workspace
RUN echo "source /opt/ros/humble/setup.bash" >> ~/.bashrc && \
    echo "source /root/ros2_ws/install/setup.bash" >> ~/.bashrc

RUN echo "#!/bin/bash\nset -e\nsource /opt/ros/humble/setup.bash\nsource /root/ros2_ws/install/setup.bash\nexec \"\$@\"" > /entrypoint.sh && \
    chmod +x /entrypoint.sh

WORKDIR /root/ros2_ws
ENTRYPOINT ["/entrypoint.sh"]
CMD ["bash"]
