#! /usr/bin/env sh

set -e

#################################
############ CONFIG #############
#################################

VM_NAME="victim"
DEBIAN_ISO_URL="https://get.debian.org/images/archive/11.6.0/amd64/iso-cd/debian-11.6.0-amd64-netinst.iso"
DEBIAN_ISO_HASH="224cd98011b9184e49f858a46096c6ff4894adff8945ce89b194541afdfd93b73b4666b0705234bd4dff42c0a914fdb6037dd0982efb5813e8a553d8e92e6f51"

#################################
######## INTERNAL CONFIG ########
#################################

BYELL='\033[1;32m' # bold yellow
RST='\033[0m' # reset colour

echo -e "${BYELL}Downloading Debian ISO${RST}"

if [ ! -f "./debian.iso" ]; then

    # Unpatched version of Debian containing CVE-2022-0492 vulnerability
    wget -q -O debian.iso "$DEBIAN_ISO_URL"

fi

echo -e "${BYELL}Validating downloaded ISO file${RST}"
echo "$DEBIAN_ISO_HASH debian.iso" | sha512sum --check

echo -e "${BYELL}Creating Victim VM${RST}"

VBoxManage createvm --name [MACHINE NAME] --ostype [Os Type, ex: "Debian_64"] --register --basefolder `pwd` 


echo -e "${BYELL}Installing base OS on Victim VM${RST}"


echo -e "${BYELL}Installing vulnerable components on Victim VM${RST}"


echo -e "${BYELL}Creating vulnerable container${RST}"


echo -e "${BYELL}Done! You can now run the attack${RST}"
