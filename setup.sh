#! /usr/bin/env sh

set -e

#################################
############ CONFIG #############
#################################

BRED='\033[1;31m' # bold red
BGREEN='\033[1;32m' # bold green
BYELL='\033[1;33m' # bold yellow
BON='\033[1m' # bold 
BOFF='\033[21m' # default intensity
RST='\033[0m' # reset colour

VM_USER="vmuser"
VM_NAME="victim"
VM_USER_KEY="vm_user_ssh_key"

#################################
######### INSTALLATION ##########
#################################

# Ensure that script is running on Debian GNU/Linux
echo -en "${BYELL}Checking compatibility...${RST}"
OS_RELASE=$((lsb_release -s -i))

if [ "$OS_RELASE" != "Debian" ]; then
    echo ""
    echo -e "${BRED}The setup script currently supports Debian GNU/Linux only.${RST}"
    exit 1
fi

echo -e "${BYELL} ok${RST}"

echo -e "${BYELL}Installing Virtualbox${RST}"
ansible-playbook -i ansible/hosts ansible/setup_virtualbox.yml --ask-become

echo -e "${BGREEN}Please install VM OS, by connecting via RDP.${RST}"
echo "During installation set the following:"
echo "\t\t* Configure network using interface 0"
echo "\t\t* Create user $VM_USER with sudo privileges"
echo "\t\t* Note down the user password"
echo "\t\t* Select ssh server during installation"

read -n 1 -s -r -p "${BON}When done with installation, press any key to continue${BOFF}"

# eject installation dvd, disalbe rdp, start VM
echo -e "${BYELL}Restarting VM${RST}"
VBoxManage controlvm "$VM_NAME" acpipowerbutton
VBoxManage storageattach "$VM_NAME" --storagectl "IDE Controller" --port 0 --device 1 --type dvddrive --medium "none"
VBoxManage modifyvm "$VM_NAME" --vrde off

# create ssh key if it does not exist
echo -e "${BYELL}Configuring ssh on VM${RST}"

SSH_KEY_PATH="ansible/roles/ssh.configure/files/$VM_USER_KEY"
if [ ! -f "$SSH_KEY_PATH" ]; then
    ssh-keygen -b 2048 -t rsa -N '' -f "SSH_KEY_PATH"
fi

# the host-only interface from host <-> VM communication is not yet configured
# hence, in the playbook below, ansible_host is manually overridden
#
# additionally, since ssh public key authentication is not configured yet
# ansible will authenticate via password-based auth

ansible-playbook -i ansible/hosts \
    --extra-vars "ansible_host=192.168.56.101" \
    --ask-pass \
    ansible/configure_host.yml

echo -e "${BYELL}Installing vulnerable components on Victim VM${RST}"
#    roles:
#      TODO install docker on VM
#      TODO configure port forwarding
#      TODO print kernel and cgroup version

echo -e "${BYELL}Creating vulnerable container${RST}"
#      TODO build alpine guest from dockerfile
#      TODO install ssh server
ansible-playbook -i ansible/hosts \
    --ask-pass \
    --ssh-common-args "-i $SSH_KEY_PATH" \
    ansible/configure_container.yml

# TODO start container with limited privileges

echo -e "${BGREEN}Summary of installation${RST}"
echo "The following components have been installed"
echo -e "\t\t * Virtualized victim OS:"
ansible -i ansible/hosts -m ping victim

echo -e "\t\t * Exploit entry point: host \"container\" listening for SSH connections"
ansible -i ansible/hosts -m ping container

echo -e "${BGREEN}You can now run the attack!${RST}"

