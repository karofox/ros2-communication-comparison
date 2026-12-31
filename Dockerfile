# syntax=docker/dockerfile:1
FROM ubuntu:26.04

ARG USERNAME=dev
ARG USER_UID=1000
ARG USER_GID=${USER_UID}
ARG PROJECT_NAME=communication_comparison

ENV ROS_DISTRO=lyrical
ENV ROS_WS=/home/${USERNAME}/ws
ENV RMW_IMPLEMENTATION=rmw_fastrtps_cpp

SHELL ["/bin/bash", "-o", "pipefail", "-c"]

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
    build-essential \
    ca-certificates \
    cmake \
    curl \
    git \
    locales \
    sudo \
    libssl-dev \
    && rm -rf /var/lib/apt/lists/*

RUN locale-gen en_US en_US.UTF-8
ENV LANG=en_US.UTF-8

RUN curl -sSL https://raw.githubusercontent.com/ros/rosdistro/master/ros.key -o /usr/share/keyrings/ros-archive-keyring.gpg
RUN echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/ros-archive-keyring.gpg] http://packages.ros.org/ros2/ubuntu $(. /etc/os-release && echo $UBUNTU_CODENAME) main" > /etc/apt/sources.list.d/ros2.list

RUN apt-get update && apt-get upgrade -y \
    && DEBIAN_FRONTEND=noninteractive apt-get -y --quiet --no-install-recommends install \
    ros-${ROS_DISTRO}-ros-base \
    ros-dev-tools \
    && rm -rf /var/lib/apt/lists/*

RUN userdel -r ubuntu \
    && groupadd --gid ${USER_GID} ${USERNAME} \
    && useradd -s /bin/bash --uid ${USER_UID} --gid ${USER_GID} -m ${USERNAME} \
    && echo ${USERNAME} ALL=\(root\) NOPASSWD:ALL > /etc/sudoers.d/${USERNAME} \
    && chmod 0440 /etc/sudoers.d/${USERNAME}

COPY --chmod=755 scripts/entrypoint.sh /entrypoint.sh

USER ${USERNAME}

COPY --chown=${USERNAME}:${USERNAME} . ${ROS_WS}/src/${PROJECT_NAME}
WORKDIR ${ROS_WS}/src/${PROJECT_NAME}

RUN source "/opt/ros/${ROS_DISTRO}/setup.bash" \
    && ./scripts/build.sh

RUN echo "source \"/opt/ros/${ROS_DISTRO}/setup.bash\"" >> "/home/${USERNAME}/.bashrc" && \
    echo "source \"${ROS_WS}/src/${PROJECT_NAME}/install/setup.bash\"" >> "/home/${USERNAME}/.bashrc"

ENTRYPOINT [ "/entrypoint.sh" ]
CMD ["/bin/bash"]
