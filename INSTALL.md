# Installation

This document describes how to escape a Docker container on a vulnerable host by providing a Minimum Working Example (MWE) for running the exploit. The vulnerability considered in this project pertains to an insecure installation of container environments relying on cgroups v1, as well as a Docker container
running with certain capabilities. The attacker is assumed to have gained access to a container, and the exploit allows to break out from the container and obtain a root shell on the underlying host.

In order to reproduce the vulnerability and attack, the following components are installed and configured:
- A vulnerable GNU/Linux host running `cgroups v1`.
- A Docker environment running an unprivileged container with certain root capabilities.

Since the exploit requires running a particular version of the Linux kernel (supportng cgroups v1), the vulnerable operating system needs to be virtualized. The vulnerable virtualized system is then configured to run containers, and a minimal container is provided as the exploit entrypoint.

The attack allows to gain privileged access to the vulnerable host by executing a malicious payload, which in this example is chosen to be a reverse shell.
In order for the reverse shell to work, the MWE must simulate a container exposed to the Internet. An illustration of the setup as well as networking is provided in the next section.

## Virtualized Infrastructure

![MWE network layout](assets/images/network.png)

*Network layout of the MWE.*

The outer layer of the infrastructure is a virtualization engine, which allows to virtualize a version of Debian GNU/Linux containing the vulnerability exploited in the attack. The vulnerable host is virtualized using Oracle Virtualbox, which is automatically installed and configured by the provided set up script.

The virtualbox host is equipped with two virtual network interfaces:
- A NAT interface that allows the virtualized system to access the Internet. This is required in order for the virtualized guest to be able to download and install software during setup.
- A [host-only interface](https://docs.oracle.com/en/virtualization/virtualbox/6.0/user/network_hostonly.html) that will be used to expose the container, belonging to virtual network `192.168.58.0/24` and simulating the Internet.

The guest VM is connected both to the NATed network (in order to be able to install software from the Internet), as well as the internal host-only network. The guest VM is managed by ansible and is accessible via ssh on
`192.168.58.2` on tcp port `22`.

**Note:** *authenticating via ssh to the VM is only required by the setup script in order to configure the VM, install Docker and download container images, and is not required by the attack itself.*

The vulnerable VM runs a container environment, as well as container that serves as the entrypoint for the attack. The container is exposed to network `192.168.58.0/24` and listens for ssh connections on port `2222` (the VM takes care of port forwarding via DNAT).
The container is managed by ansible which will be used to automate the attack. SInce the exploit assumes that the attacker has access to the container, running the attack via ansible simulates the attacker entering the container via ssh. Importantly, the attack script does not need access to the underlying VM, but only to the container.


## Installing dependencies

The installation script assumes that localhost is running Debian GNU/Linux, and it makes use of ansible roles to install a full virtualbox environment, configure a guest virtual machine, set up Docker inside the virtual machine, and finally running a container within the VM. In order for the setup script to work, the following dependencies are required:
```bash
apt install lsb-release netcat-openbsd libcap2 openssh-client
```
Furthermore, to run ansible, a Python 3 interpreter is required
```bash
apt install python3-pip
```
Next, ansible (and some dependencies) should be installed an available in the PATH. This can be done via `pip`:

```bash
pip3 install -r requirements.txt
```
or via the system's package manager
```bash
apt install ansible python3-apt python3-netaddr
```
Finally, a RDP client is required for installing the VM base operating system
```bash
apt install vinagre
```

## Setting up the MWE

The provided `setup.sh` script installs and configure all required components reproduce a minimal example of the attack. The setup script performs the following actions:

1. Create a ssh key-pair in order to manage the virtual machine as well as the docker container with ansible
2. 

## Running the attack
