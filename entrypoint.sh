#!/bin/bash
# entrypoint.sh

# Source ROS setup
source /opt/ros/$ROS_DISTRO/setup.bash
if [ -f /ros2_ws/install/setup.bash ]; then
    source /ros2_ws/install/setup.bash
fi

# Keep container alive with bash
exec "$@"