#! /usr/bin/env sh

set -e

BYELL='\033[1;93m' # bold yellow
BRED='\033[1;31m' # bold red
RST='\033[0m' # reset colour

echo -e "${BYELL}Installing Virtualbox${RST}"

# The official Debian Fasttrack Virtualbox packages depend on tons of X-related libraries
# so the upstream Oracle version is used (which has fewer X dependencies). No truly headless 
# precompiled binaries are available unfortunately.

sudo apt update
sudo apt install lsb-release

# configuring the package manager
echo "deb [arch=amd64] https://download.virtualbox.org/virtualbox/debian $(lsb_release -cs) contrib" | sudo tee  /etc/apt/sources.list.d/virtualbox.list
wget -q -O - https://www.virtualbox.org/download/oracle_vbox_2016.asc | sudo apt-key add -

sudo apt update
sudo apt install virtualbox-7.1

# While the victim VM will run in headless mode, a RDP connection is needed
# in order to install the base OS. In Virtualbox, RDP support is enabled using
# Oracle's extension package, which is downloaded below

echo -e "${BYELL}Downloading extension pack${RST}"

wget -q https://download.virtualbox.org/virtualbox/7.1.4/Oracle_VirtualBox_Extension_Pack-7.1.4.vbox-extpack
echo "9dd60ef3c52c2a318fbbb6faace5862a299b61f678a579988869865dcf7390b6 Oracle_VirtualBox_Extension_Pack-7.1.4.vbox-extpack" | sha256sum --check

echo -e "${BRED}Virtualbox installation has modified your system's kernel and requires a reboot. ${RST}"

VBoxManage extpack install Oracle_VirtualBox_Extension_Pack-7.1.4.vbox-extpack
