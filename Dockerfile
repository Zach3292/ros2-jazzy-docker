FROM ros:jazzy
SHELL ["/bin/bash", "-c"]

# -----------------------------
# Setup ROS environment in bashrc
# -----------------------------
RUN echo "source /opt/ros/$ROS_DISTRO/setup.bash" >> ~/.bashrc
RUN echo "if [ -f /ros2_ws/install/setup.bash ]; then source /ros2_ws/install/setup.bash; fi" >> ~/.bashrc

# -----------------------------
# Install dependencies
# -----------------------------
RUN apt-get -o Acquire::ForceIPv4=true update --fix-missing

RUN apt-get update && apt-get install -y \
    libasio-dev \
    && rm -rf /var/lib/apt/lists/*

RUN apt-get update --fix-missing && \
    apt-get install -y git \
    nano \
    vim \
    tmux \
    python3-pip \
    python3-tk \
    python3-transforms3d \
    libeigen3-dev 

RUN apt-get install -y ros-$ROS_DISTRO-rviz2 \
    ros-$ROS_DISTRO-ackermann-msgs \
    ros-$ROS_DISTRO-nav-msgs \
    ros-$ROS_DISTRO-sensor-msgs \
    ros-$ROS_DISTRO-geometry-msgs \
    ros-$ROS_DISTRO-std-msgs \
    ros-$ROS_DISTRO-tf2 \
    ros-$ROS_DISTRO-tf2-ros \
    ros-$ROS_DISTRO-tf2-geometry-msgs \
    ros-$ROS_DISTRO-navigation2 \
    ros-$ROS_DISTRO-nav2-bringup \
    ros-$ROS_DISTRO-nav2-amcl \
    ros-$ROS_DISTRO-robot-localization \
    ros-$ROS_DISTRO-xacro \
    ros-$ROS_DISTRO-udp-msgs \
    ros-$ROS_DISTRO-teleop-twist-keyboard \
    ros-$ROS_DISTRO-joy-teleop \
    ros-$ROS_DISTRO-joy \
    ros-$ROS_DISTRO-joint-state-publisher \
    ros-$ROS_DISTRO-tf-transformations \
    ros-$ROS_DISTRO-web-video-server \
    ros-$ROS_DISTRO-rosbridge-server \
    ros-$ROS_DISTRO-rtabmap-ros \
    ros-$ROS_DISTRO-rqt \
    ros-$ROS_DISTRO-rqt-common-plugins \
    ros-$ROS_DISTRO-rqt-tf-tree \
    ros-$ROS_DISTRO-rqt-reconfigure \
    ros-$ROS_DISTRO-rqt-image-view \
    ros-$ROS_DISTRO-camera-calibration

RUN apt-get install -y x11-apps \
    x11-apps xterm \
    clang-format \
    openssh-client \
    iputils-ping \
    libnss-mdns \
    git \
    imagemagick

RUN apt-get update --fix-missing && \
    apt-get install -y python3-matplotlib \
    python3-scipy 

RUN pip3 install control minilink graphviz --break-system-packages

RUN echo "export RCUTILS_COLORIZED_OUTPUT=1 " >> ~/.bashrc

RUN echo -e "b() { \n    source /opt/ros/$ROS_DISTRO/setup.bash\n    cd /ros2_ws || exit \n   colcon build "$@" --symlink-install\n    source install/local_setup.bash\n   \n}" >> ~/.bashrc

RUN sed -i 's/#force_color_prompt=yes/force_color_prompt=yes/' ~/.bashrc && \
    sed -i '/if \[ "$color_prompt" = yes \]; then/,/else/ s/\[01;32m\\\]/[01;35m\\]/; /if \[ "$color_prompt" = yes \]; then/,/else/ s/\[01;34m\\\]/[01;36m\\]/' ~/.bashrc

# -----------------------------
# Setup environment & entrypoint
# -----------------------------
ENV ROS_DOMAIN_ID=1
ENV MPLBACKEND=TkAgg
WORKDIR /ros2_ws

COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

ENTRYPOINT ["/entrypoint.sh"]
CMD ["bash"]

