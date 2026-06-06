#!/usr/bin/bash
distro=uy
hostname=empty
username=empty
reg="Asia/Dubai"
pt=empty

echo "[[ Welcome to UY distro installation, please answer the following prompts carefully ]]"
echo "!! Note: Distro is based on Arch-Linux, The installation follows the same process, if you encounter any errors refer to https://wiki.archlinux.org or wikiman"

read -p "- Hostname? -> " hostname
read -p "- Username? -> " username
read -p "- Partition[[Carefully]] -> " pt

echo "[[ User: $username - Host: $hostname - Partition: $pt ]]"
echo "[[ Sure to continue? Press C+Ctrl to cancel or Enter to continue ]]"

read -p "-> "



# Section 01 -> making sure everything is unmounted.
echo ""
echo "!! Don't worry if any errors appears here, doing some in case functions."
umount -R /mnt
umount -R ${pt}1
umount -R ${pt}2
umount -R /mnt/boot
echo -e "\n\n\n"

# Section 1 -> Starting with partition
echo "!! Starting with the partitioning of $pt"
parted -s $pt mklabel gpt
parted -s $pt mkpart primary fat32 1MiB 512MiB
parted -s $pt set 1 esp on # makes partition 1 an efi system
parted -s $pt mkpart primary ext4 512MiB 100%
echo ""
echo "!! Done with partitioning $pt"
echo ""

# Section 2 -> Formatting
echo "!! Starting with formatting"
mkfs.fat -F 32 ${pt}1
mkfs.ext4 -L "$distro" ${pt}2
echo ""
echo "!! Done with formatting"
echo ""

# Section 3 -> Mounting
echo "!! Starting with mounting ${pt}2 to /mnt"
mount ${pt}2 /mnt
mkdir -p /mnt/boot
mount ${pt}1 /mnt/boot
echo ""
echo "!! Done with mounting"
echo ""

echo -e "\t If no errors appeared, then everything is fine! Do you want to continue the installation?"
read

# Section 4 -> Installing essential packages
echo -e "\n\t Installing essential packages into /mnt"
pacstrap /mnt >/dev/null
pacstrap /mnt base base-devel linux linux-firmware --noconfirm >/dev/null
echo -e "\t Waiting for the installation to finish.."
echo -e "\t Done with installation, Now let's generate a fstab before heading into arch-chroot"

# Section 5 -> Generating filesystem layout
echo -e "\t Generating fstab"
genfstab -U /mnt | tee /mnt/etc/fstab
echo -e "\t If it printed the layout correctly, In case of an error feel free to cancel"
read



