# ROS 2 Jazzy Docker Setup

This repository provides a ROS 2 Jazzy Docker environment for Ubuntu (build locally) and Windows (run pre-built image via Docker Desktop).

---

# Option 1: Windows (Docker Desktop + WSL 2 — No Build Required)

Use this option if you want to download the pre-built image from Docker Hub and run it on Windows 11 (or updated Windows 10) with GUI support and **no extra X-server software**.

### 1. Prerequisites
1. Install **Docker Desktop for Windows** (with the **WSL 2** backend enabled) and enable WSL integration for your WSL distro (**Settings → Resources → WSL Integration**).
2. In Docker Desktop, go to **Settings → Resources → Network** and enable **Enable host networking** (required for host Wi-Fi / ROS 2 network access).

### 2. Run and Stop with Docker Compose (WSL 2 Terminal)
1. Open your **WSL 2 terminal** (e.g., Ubuntu from the Start Menu) and create `~/ros2_ws/docker-compose.yml`:
   ```yaml
   services:
     racecar:
       image: zach3292/ros2-jazzy-docker-racecar:latest
       container_name: racecar
       network_mode: host
       environment:
         - DISPLAY=${DISPLAY}
       volumes:
         - ~/ros2_ws/src:/ros2_ws/src:rw
         - /mnt/wslg/.X11-unix:/tmp/.X11-unix:rw
       stdin_open: true
       tty: true
       working_dir: /ros2_ws
   ```
2. In your WSL 2 terminal, inside `~/ros2_ws`:
   - **Start:**
     ```bash
     docker compose up -d
     ```
   - **Open a terminal inside the container:**
     ```bash
     docker exec -it racecar bash
     ```
   - **Build your ROS 2 workspace (inside the container):**
     ```bash
     b
     ```
   - **Stop:**
     ```bash
     docker compose down
     ```

### 3. Using a USB Controller on Windows (Optional)
Windows does not pass USB devices into Docker automatically. If you want to use a USB game controller / joystick:

1. **Install `usbipd-win`** (one-time setup) in PowerShell:
   ```powershell
   winget install --interactive --exact dorssel.usbipd-win
   ```
2. **Plug in your USB controller**, then list USB devices in PowerShell:
   ```powershell
   usbipd list
   ```
   Find your controller and note its **BUSID** (for example, `1-4`).
3. **Share the device** (one-time per device, run PowerShell **as Administrator**):
   ```powershell
   usbipd bind --busid <BUSID>
   ```
4. **Attach it to WSL / Docker** (use `--auto-attach` so it automatically reconnects whenever you plug it in):
   ```powershell
   usbipd attach --wsl --auto-attach --busid <BUSID>
   ```
5. Inside the container, verify it is detected:
   ```bash
   ls /dev/input/js*
   ```

---

# Option 2: Ubuntu (Build Locally)

## Cloning the repo

You need to clone the repo inside your ros2 workspace at ~/ros2_ws/src

# Making the entrypoint executable

execute the following command while inside the repo:
```bash
chmod +x entrypoint.sh
```
# Building and running the docker
 First, you'll need to install docker and related packages: 
 - Installation: https://docs.docker.com/engine/install/ubuntu/
 Docker also needs root-level access.
- Add docker group:
```bash
sudo groupadd docker
```
- Join group:
```bash
sudo usermod -aG docker $USER
```
- Reboot your computer:
```bash
reboot
```
- Ensure that it worked:
```bash
groups
```

# Modifying your .bashrc
The *.bashrc* file is a **shell configuration file**. Everytime you open a terminal, a bash session starts, executing the *.bashrc*. You'll need to add a couple of macros and functions in your .bashrc to work efficiently.

- Open the .bashrc with the gedit editor (simplest editor)
```bash
gedit ~/.bashrc
```
- At the bottom of the file, copy:
```
# Additions
alias racecar-build='xhost +local:docker && cd ~/ros2_ws/src/ros2-jazzy-docker && docker compose build'
alias racecar-up='cd ~/ros2_ws/src/ros2-jazzy-docker && docker compose up -d && xhost +local:docker'
alias racecar-down='cd ~/ros2_ws/src/ros2-jazzy-docker && docker compose down'
alias racecar-bash='docker exec -it racecar bash'
alias racecar-nuke='docker system prune -a --volumes'
alias racecar-space='docker system df'
alias racecar-list='docker ps'
```
- Here's an important overview of what each macros and function mean:
1. *racecar-build* : this command will build the *racecar* docker container.
2. *racecar-up* : this command starts the *racecar* docker.
3. *racecar-down* : this command stops the *racecar* docker.
4. *racecar-bash* : this command allows you to start a bash session in the docker container. In other words, the docker container is isolated from your host machine. Therefore, you can't access or do anything in the container from your host terminal... You need to open the docker's terminal, with racecar-bash.
5. *racecar-space* : this will give you a summary of the space being taken on your host machine by the docker images.
6. *racecar-nuke* : this command destroys every docker image. It can be pretty useful if you have plenty of docker images on your host machine taking a lot of space (check using racecar-space)
7. *racecar-list* : this command will give you the list of the dockers running on your host machine.
8. b : this function handles the building of all the ROS2 packages using *colcon build*. **IMPORTANT: You can run it from anywhere on your docker terminal. Meaning you can't use the 'b' command from your host machine.**


- Build the docker container:
```bash
racecar-build
```
(it may take a while, especially the first time, don't worry)
- Start the docker container:
```bash
racecar-up
```
- Check to make sure that the docker is running:
```bash
racecar-list
```
- Open a bash session in the docker:

```bash
racecar-bash
```

- Automatically build package with symlink install and source inside the docker:

```bash
b
```

- Leave the bash session in the docker

```bash
exit
```

- Close the docker container:

```bash
racecar-down
```

You can now work inside the docker container with ROS2 installed, you can have multiple terminal open with the racecar-bash command at the same time
When you are done simply exit out of the container and close it
