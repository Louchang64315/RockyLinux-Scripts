#!/bin/bash

# 确保以 root 权限运行
if [ "$EUID" -ne 0 ]; then 
  echo "请以 root 权限运行此脚本"
  exit
fi

echo "正在更新系统并安装 vsftpd..."
dnf update -y
dnf install vsftpd -y

# 备份原始配置
cp /etc/vsftpd/vsftpd.conf /etc/vsftpd/vsftpd.conf.bak

# 修改配置 (允许本地用户运行，禁用匿名访问)
sed -i 's/anonymous_enable=YES/anonymous_enable=NO/g' /etc/vsftpd/vsftpd.conf
sed -i 's/local_enable=NO/local_enable=YES/g' /etc/vsftpd/vsftpd.conf
sed -i 's/write_enable=NO/write_enable=YES/g' /etc/vsftpd/vsftpd.conf
sed -i 's/#chroot_local_user=YES/chroot_local_user=YES/g' /etc/vsftpd/vsftpd.conf

# 解决 chroot 权限限制问题 (可选)
echo "allow_writeable_chroot=YES" >> /etc/vsftpd/vsftpd.conf

# 配置防火墙
echo "配置防火墙..."
firewall-cmd --permanent --add-service=ftp
firewall-cmd --reload

# 启动并设置自启
systemctl enable vsftpd
systemctl start vsftpd

echo "vsftpd 安装完成并已启动！"
