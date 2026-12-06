# 6. Provisioning Automation

To make the entire HTTPS and firewall configuration reproducible without manual intervention, the deployment was automated via Vagrant shell provisioning (`apache2-provision.sh`) and an idempotent Ansible playbook.

## 6.1. Automated Shell Provisioning (`apache2-provision.sh`)

The provisioning script installs `ufw`, `openssl`, and `ssl-cert`, opens SSH and `Apache Full` (`80/tcp`, `443/tcp`), enables `mod_ssl`, generates the self-signed certificate using `olimpo.cnf`, sets restrictive key permissions, deploys all HTTP and HTTPS VirtualHost files, and restarts Apache.

**File (`apache2-provision.sh`):**

```bash
#
# Install and configure UFW firewall (SSH + Apache Full: ports 80 and 443)
#

apt-get update
apt-get install -y ufw openssl ssl-cert
ufw allow ssh
ufw allow 80/tcp
ufw allow 443/tcp
ufw --force enable

#
# Enable Apache SSL module
#

a2enmod ssl

#
# Generate self-signed SSL certificate with SAN (*.olimpo.test) if not present
#

if [ ! -f /etc/ssl/certs/olimpo.test.crt ]; then
  openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
    -keyout /etc/ssl/private/olimpo.test.key \
    -out /etc/ssl/certs/olimpo.test.crt \
    -config /vagrant/files/mercurio.olimpo.test/olimpo.cnf
fi

chown root:ssl-cert /etc/ssl/private/olimpo.test.key
chmod 640 /etc/ssl/private/olimpo.test.key
chown root:root /etc/ssl/certs/olimpo.test.crt
chmod 644 /etc/ssl/certs/olimpo.test.crt

#
# Copy Apache configuration files (HTTP redirects + HTTPS virtual hosts)
#

cp -v /vagrant/files/mercurio.olimpo.test/apache2.conf /etc/apache2/
cp -v /vagrant/files/mercurio.olimpo.test/apolo.olimpo.test.conf /etc/apache2/sites-available/
cp -v /vagrant/files/mercurio.olimpo.test/apolo.olimpo.test.ssl.conf /etc/apache2/sites-available/
cp -v /vagrant/files/mercurio.olimpo.test/atenea.olimpo.test.conf /etc/apache2/sites-available/
cp -v /vagrant/files/mercurio.olimpo.test/atenea.olimpo.test.ssl.conf /etc/apache2/sites-available/

#
# Enable HTTP and HTTPS virtual hosts
#

a2ensite apolo.olimpo.test.conf apolo.olimpo.test.ssl.conf
a2ensite atenea.olimpo.test.conf atenea.olimpo.test.ssl.conf

#
# Test configuration and restart the service
#

apache2ctl configtest
systemctl restart apache2
```

**Command:**

```bash
vagrant provision web
```

**Output:**

```text
==> web: Running provisioner: shell...
    web: Running: inline script
    web: Hit:1 https://deb.debian.org/debian bookworm InRelease
    web: Hit:2 https://security.debian.org/debian-security bookworm-security InRelease
    web: Get:3 https://deb.debian.org/debian bookworm-updates InRelease [55.4 kB]
    web: Get:4 https://deb.debian.org/debian bookworm-backports InRelease [59.4 kB]
    web: Fetched 115 kB in 2s (64.3 kB/s)
    web: Reading package lists...
==> web: Running provisioner: dnsutils (shell)...
    web: Running: script: dnsutils
    web: Reading package lists...
    web: Building dependency tree...
    web: Reading state information...
    web: bind9-dnsutils is already the newest version (1:9.18.49-1~deb12u3).
    web: 0 upgraded, 0 newly installed, 0 to remove and 100 not upgraded.
==> web: Running provisioner: mercurio-resolv (shell)...
    web: Running: script: mercurio-resolv
    web: '/vagrant/files/mercurio.olimpo.test/resolv.conf' -> '/etc/resolv.conf'
==> web: Running provisioner: apache2 (shell)...
    web: Running: script: apache2
    web: Reading package lists...
    web: Building dependency tree...
    web: Reading state information...
    web: apache2 is already the newest version (2.4.71-1~deb12u1).
    web: 0 upgraded, 0 newly installed, 0 to remove and 100 not upgraded.
==> web: Running provisioner: apache2-provision (shell)...
    web: Running: script: apache2-provision
    web: Hit:1 https://security.debian.org/debian-security bookworm-security InRelease
    web: Hit:2 https://deb.debian.org/debian bookworm InRelease
    web: Hit:3 https://deb.debian.org/debian bookworm-updates InRelease
    web: Hit:4 https://deb.debian.org/debian bookworm-backports InRelease
    web: Reading package lists...
    web: Reading package lists...
    web: Building dependency tree...
    web: Reading state information...
    web: ufw is already the newest version (0.36.2-1).
    web: ssl-cert is already the newest version (1.1.2).
    web: ssl-cert set to manually installed.
    web: The following additional packages will be installed:
    web:   libssl3
    web: The following packages will be upgraded:
    web:   libssl3 openssl
    web: 2 upgraded, 0 newly installed, 0 to remove and 98 not upgraded.
    web: Need to get 3482 kB of archives.
    web: After this operation, 41.0 kB of additional disk space will be used.
    web: Get:1 https://security.debian.org/debian-security bookworm-security/main amd64 libssl3 amd64 3.0.22-1~deb12u2 [2040 kB]
    web: Get:2 https://security.debian.org/debian-security bookworm-security/main amd64 openssl amd64 3.0.22-1~deb12u2 [1442 kB]
    web: apt-listchanges: Reading changelogs...
    web: dpkg-preconfigure: unable to re-open stdin: No such file or directory
    web: Fetched 3482 kB in 2s (1670 kB/s)
(Reading database ... 26330 files and directories currently installed.)
    web: Preparing to unpack .../libssl3_3.0.22-1~deb12u2_amd64.deb ...
    web: Unpacking libssl3:amd64 (3.0.22-1~deb12u2) over (3.0.15-1~deb12u1) ...
    web: Preparing to unpack .../openssl_3.0.22-1~deb12u2_amd64.deb ...
    web: Unpacking openssl (3.0.22-1~deb12u2) over (3.0.15-1~deb12u1) ...
    web: Setting up libssl3:amd64 (3.0.22-1~deb12u2) ...
    web: Setting up openssl (3.0.22-1~deb12u2) ...
    web: Processing triggers for man-db (2.11.2-2) ...
    web: Processing triggers for libc-bin (2.36-9+deb12u9) ...
    web: Skipping adding existing rule
    web: Skipping adding existing rule (v6)
    web: Skipping adding existing rule
    web: Skipping adding existing rule (v6)
    web: Skipping adding existing rule
    web: Skipping adding existing rule (v6)
    web: Firewall is active and enabled on system startup
    web: Considering dependency setenvif for ssl:
    web: Module setenvif already enabled
    web: Considering dependency mime for ssl:
    web: Module mime already enabled
    web: Considering dependency socache_shmcb for ssl:
    web: Module socache_shmcb already enabled
    web: Module ssl already enabled
    web: '/vagrant/files/mercurio.olimpo.test/apache2.conf' -> '/etc/apache2/apache2.conf'
    web: '/vagrant/files/mercurio.olimpo.test/apolo.olimpo.test.conf' -> '/etc/apache2/sites-available/apolo.olimpo.test.conf'
    web: '/vagrant/files/mercurio.olimpo.test/apolo.olimpo.test.ssl.conf' -> '/etc/apache2/sites-available/apolo.olimpo.test.ssl.conf'
    web: '/vagrant/files/mercurio.olimpo.test/atenea.olimpo.test.conf' -> '/etc/apache2/sites-available/atenea.olimpo.test.conf'
    web: '/vagrant/files/mercurio.olimpo.test/atenea.olimpo.test.ssl.conf' -> '/etc/apache2/sites-available/atenea.olimpo.test.ssl.conf'
    web: Site apolo.olimpo.test already enabled
    web: Site apolo.olimpo.test.ssl already enabled
    web: Site atenea.olimpo.test already enabled
    web: Site atenea.olimpo.test.ssl already enabled
    web: Syntax OK
```

Running `vagrant provision web` applies the entire HTTPS and firewall setup idempotently, ending with `Syntax OK` and the Apache service restarted.