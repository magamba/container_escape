#! /usr/bin/env sh

set -e

#################################
######## INTERNAL CONFIG ########
#################################

BYELL='\033[1;93m' # bold yellow
BRED='\033[1;31m' # bold red
RST='\033[0m' # reset colour

echo -e "${BYELL}Installing Virtualbox${RST}"

# Virtualbox on Debian is shipped via the Debian Fast Track project
# so the Fast Track repo should be enabled. Fast Track in turn depends
# on backports.

sudo apt update
sudo apt install lsb-release

echo "deb https://deb.debian.org/debian $(lsb_release -cs)-backports main" | sudo tee /etc/apt/sources.list.d/backports.list

sudo apt update
sudo apt install fasttrack-archive-keyring

echo "deb https://fasttrack.debian.net/debian-fasttrack/ $(lsb_release -cs)-fasttrack main contrib" | sudo tee /etc/apt/sources.list.d/fasttrack.list
echo "deb https://fasttrack.debian.net/debian-fasttrack/ $(lsb_release -cs)-backports-staging main contrib" | sudo tee -a /etc/apt/sources.list.d/fasttrack.list

sudo apt update
sudo apt install virtualbox virtualbox-ext-pack virtualbox-guest-utils

# Note: while the victim VM will run in headless mode, a RDP connection is needed
# in order to install the base OS. In Virtualbox, RDP support is enabled using
# Oracle's guest-additions package, which is installed below

echo -e "${BRED}Virtualbox installation has modified your system's kernel and requires a reboot. ${RST}"

