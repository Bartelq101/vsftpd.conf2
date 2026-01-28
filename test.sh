#!/bin/bash

### INSTALACJA PAKIETÓW ###
apt update
apt install -y vsftpd openssl wget

### POBRANIE KONFIGURACJI ###
wget -O /etc/vsftpd.conf \
https://github.com/Bartelq101/vsftpd.conf-file/releases/download/Release/vsftpd.conf

### UPEWNIENIE SIĘ ŻE KATALOG ISTNIEJE ###
mkdir -p /var/run/vsftpd/empty

### RESTART USŁUGI ###
systemctl unmask vsftpd
systemctl enable vsftpd
systemctl restart vsftpd

### DODAWANIE UŻYTKOWNIKA ###
read -p "Podaj nazwę nowego użytkownika (małe litery): " USERNAME
USERNAME=$(echo "$USERNAME" | tr 'A-Z' 'a-z')

adduser --shell /bin/bash "$USERNAME"

if [ $? -ne 0 ]; then
    echo "Błąd tworzenia użytkownika"
    exit 1
fi

### KATALOGI UŻYTKOWNIKA ###
mkdir -p /home/$USERNAME/odczyt
mkdir -p /home/$USERNAME/odczytzapis

echo "to jest folder odczyt" > /home/$USERNAME/odczyt/.message
echo "to jest folder odczytzapis" > /home/$USERNAME/odczytzapis/.message

chown -R $USERNAME:$USERNAME /home/$USERNAME

chmod 755 /home/$USERNAME
chmod 555 /home/$USERNAME/odczyt
chmod 555 /home/$USERNAME/odczytzapis
chmod 644 /home/$USERNAME/odczyt/.message
chmod 644 /home/$USERNAME/odczytzapis/.message

### FTP ANONIMOWY ###
mkdir -p /srv/ftp/incoming
chown root:ftp /srv/ftp/incoming
chmod 775 /srv/ftp/incoming

echo "tylko odczyt" > /srv/ftp/.message
echo "możesz szaleć" > /srv/ftp/incoming/.message

chmod 644 /srv/ftp/.message
chmod 644 /srv/ftp/incoming/.message

### KONIEC ###
echo "Vsftpd skonfigurowane, użytkownik $USERNAME dodany."
