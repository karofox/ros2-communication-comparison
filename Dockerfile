# syntax=docker/dockerfile:1
FROM ubuntu:26.04

ARG USERNAME=dev
ARG USER_UID=1000
ARG USER_GID=${USER_UID}

ENV ROS_DISTRO=lyrical
ENV USERNAME=${USERNAME}
ENV USER_UID=${USER_UID}
ENV USER_GID=${USER_GID}

RUN sed -i 's/# \(.*universe\)/\1/' /etc/apt/sources.list

RUN apt-get update && apt-get -y --quiet --no-install-recommends install \
    build-essential \
    cmake \
    curl \
    git \
    python3-pip \
    python3-dev \
    gcc \
    locales \
    software-properties-common \
    sudo \
    libssl-dev \
    && rm -rf /var/lib/apt/lists/*

RUN locale-gen en_US en_US.UTF-8 && \
    update-locale LC_ALL=en_US.UTF-8 LANG=en_US.UTF-8 && \
    echo "export LANG=en_US.UTF-8" >> /etc/profile.d/locale.sh

RUN curl -sSL https://raw.githubusercontent.com/ros/rosdistro/master/ros.key -o /usr/share/keyrings/ros-archive-keyring.gpg
RUN echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/ros-archive-keyring.gpg] http://packages.ros.org/ros2/ubuntu $(. /etc/os-release && echo $UBUNTU_CODENAME) main" > /etc/apt/sources.list.d/ros2.list

RUN userdel -r ubuntu \
    && groupadd --gid ${USER_GID} ${USERNAME} \
    && useradd -s /bin/bash --uid ${USER_UID} --gid ${USER_GID} -m ${USERNAME} \
    && echo ${USERNAME} ALL=\(root\) NOPASSWD:ALL > /etc/sudoers.d/${USERNAME} \
    && chmod 0440 /etc/sudoers.d/${USERNAME}

USER ${USERNAME}
SHELL ["/bin/bash", "-o", "pipefail", "-c"]

RUN sudo apt-get update && sudo apt-get upgrade -y \
    && sudo DEBIAN_FRONTEND=noninteractive apt-get -y --quiet --no-install-recommends install \
    ros-${ROS_DISTRO}-ros-base \
    ros-dev-tools \
    && sudo rm -rf /var/lib/apt/lists/*

ARG PROJECT_NAME=communication_comparison
ENV ROS_WS=/home/${USERNAME}/ws

WORKDIR ${ROS_WS}
RUN source "/opt/ros/${ROS_DISTRO}/setup.bash" && \
    colcon build --cmake-args -DCMAKE_EXPORT_COMPILE_COMMANDS=1 && \
    colcon build --cmake-args -DSECURITY=ON --packages-select fastdds rmw_fastrtps_cpp rmw_fastrtps_dynamic_cpp rmw_fastrtps_shared_cpp

WORKDIR ${ROS_WS}/src
COPY --chown=${USERNAME} . ${PROJECT_NAME}
WORKDIR ${ROS_WS}/src/${PROJECT_NAME}

RUN source "/opt/ros/${ROS_DISTRO}/setup.bash" && \
    colcon build --cmake-args -DCMAKE_EXPORT_COMPILE_COMMANDS=1

RUN echo "source \"/opt/ros/${ROS_DISTRO}/setup.bash\"" >> "/home/${USERNAME}/.bashrc" && \
    echo "source \"${ROS_WS}/install/setup.bash\"" >> "/home/${USERNAME}/.bashrc" && \
    echo "source \"${ROS_WS}/src/${PROJECT_NAME}/install/setup.bash\"" >> "/home/${USERNAME}/.bashrc" && \
    echo "export ROS_SECURITY_KEYSTORE=\"${ROS_WS}/src/${PROJECT_NAME}/src/basic_keystore\"" >> "/home/${USERNAME}/.bashrc" && \
    echo "export ROS_SECURITY_ENABLE=true" >> "/home/${USERNAME}/.bashrc" && \
    echo "export ROS_SECURITY_STRATEGY=Enforce" >> "/home/${USERNAME}/.bashrc" && \
    echo "export RMW_IMPLEMENTATION=rmw_fastrtps_cpp" >> "/home/${USERNAME}/.bashrc"

COPY --chmod=755 scripts/entrypoint.sh /entrypoint.sh
ENTRYPOINT [ "/entrypoint.sh" ]

CMD ["/bin/bash"]
