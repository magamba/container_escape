#! /usr/bin/env bash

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
OS_RELASE=$(lsb_release -s -i)

if [ "$OS_RELASE" != "Debian" ]; then
    echo ""
    echo -e "${BRED}The setup script currently supports Debian GNU/Linux only.${RST}"
    exit 1
fi

echo -e "${BYELL} ok${RST}"

echo -e "${BYELL}Installing Virtualbox${RST}"
ansible-playbook -i ansible/hosts ansible/setup_virtualbox.yml --user "$USER" --ask-become

echo -e "${BGREEN}Please install VM OS, by connecting via RDP to localhost:3389.${RST}"
echo -e "During installation set the following:"
echo -e "\t* Configure network using interface enp0s3"
echo -e "\t* Create user $VM_USER with sudo privileges"
echo -e "\t* Note down the user password"
echo -e "\t* Select ssh server during installation"

read -n 1 -s -r -p "When done with installation, press any key to continue"

# eject installation dvd, disalbe rdp, start VM
echo ""
echo -e "${BYELL}Restarting VM${RST}"
VBoxManage controlvm "$VM_NAME" poweroff
VBoxManage storageattach "$VM_NAME" --storagectl "IDE Controller" --port 1 --device 0 --type dvddrive --medium "none"
VBoxManage modifyvm "$VM_NAME" --vrde off

# temporarily enable ssh port forwarding on NATed interface
VBoxManage modifyvm "$VM_NAME" --natpf1 "guestssh,tcp,127.0.0.1,2223,,22"

VBoxHeadless --startvm "$VM_NAME" &
sleep 10

# create ssh key if it does not exist
echo -e "${BYELL}Configuring ssh on VM${RST}"

SSH_KEY_PATH="ansible/roles/ssh.configure/files/$VM_USER_KEY"
if [ ! -f "$SSH_KEY_PATH" ]; then
    ssh-keygen -b 2048 -t rsa -N '' -f "$SSH_KEY_PATH"
fi

# the host-only interface for host <-> VM communication is not yet configured
# hence, ssh access is temporarily enabled on the NAT interface. In the playbook
# below, ansible_host is manually overridden.
#
# additionally, since ssh public key authentication is not configured yet
# ansible will authenticate via password-based auth

ansible-playbook -i ansible/hosts \
    --extra-vars "ansible_host=127.0.0.1" \
    --extra-vars "ansible_port=2223" \
    --extra-vars "vm_user_ssh_key=$VM_USER_KEY" \
    --ask-pass \
    --ask-become \
    --ssh-common-args='-o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o PubKeyAuthentication=no' \
    ansible/configure_host.yml

# gracefully shut down VM to disable NAT rules
ansible -i ansible/hosts \
    --become \
    --ask-become \
    --private-key "$SSH_KEY_PATH" \
    --ssh-common-args="-o IdentitiesOnly=yes" \
    -m community.general.shutdown victim

sleep 10
# port forwarding can now be safely removed
VBoxManage modifyvm "$VM_NAME" --natpf1 delete "guestssh"

VBoxHeadless --startvm "$VM_NAME" &
sleep 10

echo -e "${BYELL}Installing vulnerable components on Victim VM${RST}"
#    roles:
#      TODO install docker on VM
#      TODO configure port forwarding
#      TODO print kernel and cgroup version

echo -e "${BYELL}Creating vulnerable container${RST}"
#      TODO build alpine guest from dockerfile
#      TODO configure ssh server
ansible-playbook -i ansible/hosts \
    --ask-pass \
    --extra-vars "vm_user_ssh_key=$VM_USER_KEY" \
    --ssh-common-args '-o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o PubKeyAuthentication=no' \
    ansible/configure_container.yml

# TODO start container with limited privileges

echo -e "${BGREEN}Summary of installation${RST}"
echo "The following components have been installed"
echo -e "\t * Virtualized victim OS:"
ansible -i ansible/hosts -m ping victim

echo -e "\t * Exploit entry point: host \"container\" listening for SSH connections"
ansible -i ansible/hosts -m ping container

echo -e "${BGREEN}You can now run the attack!${RST}"

