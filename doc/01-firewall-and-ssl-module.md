# 1. Prerequisites: Firewall Setup and Apache SSL Module

## 1.1. Infrastructure Overview

This laboratory builds upon the two-machine Vagrant environment deployed on the `192.168.57.0/24` network, where `ns1.olimpo.test` (`192.168.57.10`) acts as the authoritative DNS server for `olimpo.test` and `mercurio.olimpo.test` (`192.168.57.11`) hosts the Apache 2.4 web server.

| Service | Hostname | Vagrant VM | IP Address | Required Open Ports |
|---|---|---|---|---|
| DNS | `ns1.olimpo.test` | `dns` | `192.168.57.10` | `53/tcp`, `53/udp`, `22/tcp` |
| Web | `mercurio.olimpo.test` | `web` | `192.168.57.11` | `22/tcp`, `80/tcp`, `443/tcp` |

---

## 1.2. Installing and Configuring UFW

Before enabling HTTPS, we install **UFW (Uncomplicated Firewall)** on `mercurio` (`vagrant ssh web`) and allow incoming traffic for SSH (`22/tcp`), HTTP (`80/tcp`), and HTTPS (`443/tcp`) directly by port, as Debian 12 does not include Ubuntu's `"Apache Full"` application profile.

**Command:**

```bash
sudo apt-get update && sudo apt-get install -y ufw
sudo ufw allow ssh
sudo ufw allow 80/tcp
sudo ufw allow 443/tcp
sudo ufw --force enable
sudo ufw status verbose
```

**Output:**

![sudo apt](img/01-apt.png)

![sudo apt (end)](img/01-apt-end.png)

![Allow SSH](img/01-allow-ssh.png)

![UFW firewall status](img/01-ufw-status.png)

The firewall is active and permits incoming connections on port `22` (SSH) and ports `80` and `443` while blocking all other unsolicited incoming traffic.

---

## 1.3. Enabling `mod_ssl` in Apache

To support SSL/TLS encryption, Apache requires the dynamic module `mod_ssl`. We enable it using `a2enmod`, restart the Apache service, and verify that `ssl_module` is loaded.

**Command:**

```bash
sudo a2enmod ssl
sudo systemctl restart apache2
sudo apache2ctl -M | grep ssl
```

**Output:**

![Enabling mod_ssl in Apache (1)](img/01-a2enmod-ssl1.png)

![Enabling mod_ssl in Apache (2)](img/01-a2enmod-ssl2.png)

The output confirms `ssl_module (shared)` is active, meaning Apache is ready to serve HTTPS connections on port `443`.