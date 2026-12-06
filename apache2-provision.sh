#
# Install and configure UFW firewall (SSH, HTTP, and HTTPS)
#

apt-get update
apt-get install -y ufw
ufw allow ssh
ufw allow 80/tcp
ufw allow 443/tcp
ufw --force enable

#
# Enable Apache SSL module
#

a2enmod ssl

#
# Copiar ficheros de configuración de apache2 que incluyen:
#
# - apache2.conf,
# - apolo.olimpo.test.conf
# - atenea.olimpo.test.conf
#

cp -v /vagrant/files/mercurio.olimpo.test/apache2.conf /etc/apache2/
cp -v /vagrant/files/mercurio.olimpo.test/apolo.olimpo.test.conf /etc/apache2/sites-available/
cp -v /vagrant/files/mercurio.olimpo.test/atenea.olimpo.test.conf /etc/apache2/sites-available/

#
# Habilitar los servidores virtuales
#

a2ensite apolo.olimpo.test.conf atenea.olimpo.test.conf

#
# Reiniciar el servicio
#

apache2ctl configtest
systemctl restart apache2