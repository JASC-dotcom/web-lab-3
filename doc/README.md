# Documentation Index — HTTP Lab 3: Secure Web Access (HTTPS)

This directory contains the step-by-step technical documentation for **HTTP Lab 3**, covering UFW firewall setup, enabling `mod_ssl`, generating a self-signed wildcard X.509 certificate (`*.olimpo.test`), securing key permissions, configuring HTTPS VirtualHosts and HTTP-to-HTTPS redirects for `apolo.olimpo.test` and `atenea.olimpo.test`, automated testing with HURL, and Infrastructure-as-Code provisioning.

## Table of Contents

| Section | Document | Description |
|---|---|---|
| **1** | [01-firewall-and-ssl-module.md](01-firewall-and-ssl-module.md) | Installing and configuring UFW (`ssh` and `Apache Full`) and enabling `mod_ssl`. |
| **2** | [02-ssl-certificates.md](02-ssl-certificates.md) | Generating the self-signed X.509 certificate with SAN (`olimpo.cnf`) and securing key permissions. |
| **3** | [03-apolo-https.md](03-apolo-https.md) | Configuring HTTPS on port 443 and automatic HTTP-to-HTTPS redirection for `apolo.olimpo.test`. |
| **4** | [04-atenea-https.md](04-atenea-https.md) | Configuring HTTPS on port 443 and automatic HTTP-to-HTTPS redirection for `atenea.olimpo.test`. |
| **5** | [05-hurl-tests.md](05-hurl-tests.md) | Automated verification of redirects, HTTPS responses, and custom error pages using HURL. |
| **6** | [06-automation.md](06-automation.md) | Automated provisioning using `apache2-provision.sh` and an Ansible playbook. |
| **7** | [07-final-deployment.md](07-final-deployment.md) | Clean deployment validation from scratch (`vagrant destroy -f` and `vagrant up`). |

## Screenshots (`doc/img/`)

| File | Description |
|---|---|
| `img/01-ufw-status.png` | Active UFW firewall rules allowing `ssh` and `Apache Full` (ports 80 and 443). |
| `img/01-a2enmod-ssl.png` | Enabling `mod_ssl` and verifying `ssl_module (shared)` in Apache. |
| `img/02-openssl-san.png` | Certificate generation with `olimpo.cnf` and Subject Alternative Name verification. |
| `img/02-ssl-permissions.png` | Restricted file ownership and permissions on `/etc/ssl/private/olimpo.test.key` and `/etc/ssl/certs/olimpo.test.crt`. |
| `img/03-apolo-cert-warning.png` | Browser security warning for the self-signed certificate on `https://apolo.olimpo.test`. |
| `img/03-apolo-https-ok.png` | `https://apolo.olimpo.test` loaded successfully over HTTPS after accepting the certificate. |
| `img/03-apolo-redirect1.png` | Apache configuration check and automatic HTTP-to-HTTPS redirection on `apolo.olimpo.test`. |
| `img/04-atenea-https-ok1.png` | `https://atenea.olimpo.test/atenea.html` loaded over HTTPS in the browser. |
| `img/04-atenea-redirect1.png` | Verification of HTTP-to-HTTPS redirection on `atenea.olimpo.test`. |
| `img/05-hurl-results.png` | Execution output of `hurl --test --insecure weblab-3.hurl` passing all checks. |
| `img/07-vagrant-up-final-end.png` | Final automated deployment from scratch without manual steps. |