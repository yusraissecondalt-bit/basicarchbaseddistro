#!/usr/bin/bash
sysname="yusrOS"
hostname="yusros"
name="yusra"
region="empty"
pt=/dev/sdb
is_usb=true

is_testing=true
#if [[ $is_testing = false ]]; then
read -p "Enter hostname: " hostname
read -p "Enter username: " name
read -p "Enter region - Must be on /usr/share/zoneinfo: " region
read -p "Enter partition path: " pt
read -p "Enter if you're installing the distro on a usb: " is_usb

echo "HOST NAME: $hostname"
echo "USER NAME: $name"
echo "CONFIGURED REGION: $region"
echo "PARTITION PATH: $pt"
echo "IS IT INSTALLED INTO A USB?: $is_usb"

echo "making and partioning $pt"
umount -R /dev/sdb1
umount -R /dev/sdb2 # just in case
parted -s $pt mklabel gpt
parted -s $pt mkpart primary fat32 1MiB 512MiB
parted -s $pt set 1 esp on
parted -s $pt mkpart primary ext4 512MiB 100%
echo "done"

echo "now fomratting the partitions"
mkfs.fat -F 32 ${pt}1
mkfs.ext4 -L "$sysname" ${pt}2
echo "done"
#fi

echo "mounting"
# just in case
umount -R /dev/sdb1
umount -R /dev/sdb2
umount -R /mnt
mount ${pt}2 /mnt
mkdir -p /mnt/boot
mount ${pt}1 /mnt/boot
echo "Mounted into /mnt"

pacstrap /mnt 
pacstrap /mnt base base-devel linux linux-firmware nano --noconfirm

genfstab -U /mnt | tee /mnt/etc/fstab
