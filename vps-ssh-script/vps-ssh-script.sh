#!/bin/bash

REMOTE_SCRIPT="./remote-script.sh"
CHECK_EXECUTION_SCRIPT="./check-execution.sh"
SSH_EXIT_SCRIPT="./ssh-exit-script.sh"

read -p "Enter server IP or domain name: " IP
read -p "Enter server root password: " PASSWORD
read -p "Enter local SSH key name: " SSH_KEY_NAME

chex() {
    source "$CHECK_EXECUTION_SCRIPT"
}

#==============================================BEGIN==============================================#
(
echo -e "\nAdding server fingerprint to known_hosts file..." && sleep 2
ssh-keyscan -H "$IP" >> ~/.ssh/known_hosts
) && chex
#===============================================END===============================================#

#==============================================BEGIN==============================================#
(
echo -e "\nSending SSH key to remote server..." && sleep 2
sshpass -p "$PASSWORD" ssh-copy-id -i ~/.ssh/"$SSH_KEY_NAME" root@"$IP"
) && chex
#===============================================END===============================================#

#==============================================BEGIN==============================================#
(
echo -e "\nSending scripts to remote server..." && sleep 2
sshpass -p "$PASSWORD" scp "$REMOTE_SCRIPT" root@"$IP":~/
sshpass -p "$PASSWORD" scp "$CHECK_EXECUTION_SCRIPT" root@"$IP":~/
sshpass -p "$PASSWORD" scp "$SSH_EXIT_SCRIPT" root@"$IP":~/
) && chex
#===============================================END===============================================#

#==============================================BEGIN==============================================#
echo -e "\nConnecting to server over SSH..." && sleep 2
ssh -i ~/.ssh/"$SSH_KEY_NAME" root@"$IP" -t "source $REMOTE_SCRIPT; /bin/bash -l"
#===============================================END===============================================#
