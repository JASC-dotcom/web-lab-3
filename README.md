# Web Lab 3 — Acceso web seguro mediante HTTPS / Autor: Jose Antonio Santiago Cabrera

Repositorio del laboratorio de seguridad web sobre Debian 12 (`mercurio.olimpo.test`) y BIND9 (`ns1.olimpo.test`). Incluye la configuración del cortafuegos UFW, la generación de certificados autofirmados con extensión SAN mediante OpenSSL, la configuración de VirtualHosts HTTPS en Apache (`apolo.olimpo.test` y `atenea.olimpo.test`), la redirección automática desde HTTP (`80`) hacia HTTPS (`443`), el aprovisionamiento automatizado con Vagrant y las pruebas funcionales con Hurl.

## Documentación detallada (`doc/`)

| Documento | Contenido |
|---|---|
| [`doc/README.md`](doc/README.md) | Índice general de la memoria de prácticas y evidencias |
| [`doc/01-ufw-and-ssl-module.md`](doc/01-firewall-and-ssl-module.md) | Instalación y reglas de UFW (`22`, `80`, `443`) y activación de `mod_ssl` |
| [`doc/02-ssl-certificates.md`](doc/02-ssl-certificates.md) | Configuración `olimpo.cnf`, generación del certificado X.509 con SAN y permisos |
| [`doc/03-apolo-https.md`](doc/03-apolo-https.md) | VirtualHost `:443` y redirección `:80` $\rightarrow$ `:443` para `apolo.olimpo.test` |
| [`doc/04-atenea-https.md`](doc/04-atenea-https.md) | VirtualHost `:443` (`Options -Indexes`) y redirección para `atenea.olimpo.test` |
| [`doc/05-hurl-tests.md`](doc/05-hurl-tests.md) | Batería de pruebas automatizadas (`weblab-3.hurl`) |
| [`doc/06-automation.md`](doc/06-automation.md) | Automatización del despliegue mediante `apache2-provision.sh` |
| [`doc/07-final-deployment.md`](doc/07-final-deployment.md) | Validación completa desde cero (`vagrant destroy -f` + `vagrant up`) |

## Arranque rápido

```powershell
vagrant validate
vagrant up
hurl --test --insecure weblab-3.hurl
```

---

## Índice de la guía de referencia (Examen)

1. [Topología, red y nombres DNS](#1-topología-red-y-nombres-dns)
2. [Estructura del proyecto](#2-estructura-del-proyecto)
3. [Gestión de máquinas con Vagrant](#3-gestión-de-máquinas-con-vagrant)
4. [Comprobaciones previas: DNS (BIND9) y Apache HTTP](#4-comprobaciones-previas-dns-bind9-y-apache-http)
5. [Configuración del cortafuegos UFW](#5-configuración-del-cortafuegos-ufw)
6. [Generación del certificado autofirmado con OpenSSL y SAN](#6-generación-del-certificado-autofirmado-con-openssl-y-san)
7. [Protección de clave privada y certificado](#7-protección-de-clave-privada-y-certificado)
8. [Configuración de Apache para HTTPS (`mod_ssl` y VirtualHosts `:443`)](#8-configuración-de-apache-para-https-mod_ssl-y-virtualhosts-443)
9. [Redirección automática de HTTP (`80`) a HTTPS (`443`)](#9-redirección-automática-de-http-80-a-https-443)
10. [Validación con `curl`, Hurl y navegador](#10-validación-con-curl-hurl-y-navegador)
11. [Automatización completa (`apache2-provision.sh`)](#11-automatización-completa-apache2-provisionsh)
12. [Diagnóstico rápido de errores](#12-diagnóstico-rápido-de-errores)
13. [Chuleta de comandos por máquina](#13-chuleta-de-comandos-por-máquina)

---

## 1. Topología, red y nombres DNS

El entorno consta de dos máquinas virtuales Debian 12 conectadas en red privada (`192.168.57.0/24`):

| Máquina Vagrant | Hostname | IP | Servicio | Función |
|---|---|---:|---|---|
| `dns` | `ns1.olimpo.test` | `192.168.57.10` | BIND9 (`named`) | Servidor DNS autoritativo de `olimpo.test` |
| `web` | `mercurio.olimpo.test` | `192.168.57.11` | Apache2 + UFW | Servidor web HTTP/HTTPS |

### Registros DNS de la zona `olimpo.test`

```dns
mercurio  IN  A      192.168.57.11
apolo     IN  CNAME  mercurio
atenea    IN  CNAME  mercurio
```

### Puertos implicados

| Puerto | Protocolo | Servicio | Función |
|---:|---|---|---|
| `22` | TCP | SSH | Acceso administrativo (`vagrant ssh`) |
| `53` | TCP/UDP | DNS | Resolución de nombres en `ns1.olimpo.test` |
| `80` | TCP | HTTP | Recibe peticiones sin cifrar y devuelve `302 Found` hacia HTTPS |
| `443` | TCP | HTTPS | Sirve el contenido cifrado mediante TLS (distingue sitios por SNI) |

---

## 2. Estructura del proyecto

```text
web-lab-3/
├── Vagrantfile
├── README.md
├── apache2-provision.sh
├── weblab-3.hurl
├── doc/
│   └── ...
└── files/
    ├── apolo.olimpo.test/
    │   ├── apolo.html
    │   ├── apolo1.txt
    │   ├── apolo2.txt
    │   └── messages/404.html
    ├── atenea.olimpo.test/
    │   ├── atenea.html
    │   ├── atenea1.txt
    │   ├── atenea2.txt
    │   └── messages/404.html
    ├── mercurio.olimpo.test/
    │   ├── apache2.conf
    │   ├── resolv.conf
    │   ├── olimpo.cnf
    │   ├── apolo.olimpo.test.conf
    │   ├── apolo.olimpo.test.ssl.conf
    │   ├── atenea.olimpo.test.conf
    │   └── atenea.olimpo.test.ssl.conf
    └── ns1.olimpo.test/
        ├── named
        ├── named.conf.local
        ├── named.conf.options
        ├── olimpo.test.dns
        ├── 192.168.57.dns
        └── resolv.conf
```

> **Importante en Windows:** Guarda todos los archivos `.sh`, `.conf`, `.cnf` y `.hurl` con finales de línea **LF** (Unix) y nunca CRLF. Al editar archivos `.conf` o Markdown, verifica que las URLs estén en texto plano (`https://apolo.olimpo.test/`) y no formateadas como enlaces Markdown (`[url](url)`).

---

## 3. Gestión de máquinas con Vagrant

Desde PowerShell en la carpeta raíz del proyecto:

```powershell
vagrant validate          # Comprobar sintaxis del Vagrantfile
vagrant up                # Levantar y aprovisionar dns y web
vagrant status            # Ver estado de las máquinas
vagrant ssh dns           # Entrar por SSH a ns1.olimpo.test
vagrant ssh web           # Entrar por SSH a mercurio.olimpo.test
vagrant provision web     # Re-ejecutar solo el aprovisionamiento del servidor web
vagrant provision dns     # Re-ejecutar solo el aprovisionamiento del servidor DNS
vagrant halt              # Apagar las máquinas sin borrarlas
vagrant destroy -f        # Eliminar las máquinas por completo (pruebas desde cero)
```

---

## 4. Comprobaciones previas: DNS (BIND9) y Apache HTTP

### 4.1. En `dns` (`ns1.olimpo.test`)

```bash
sudo systemctl status named
sudo named-checkconf
sudo named-checkzone olimpo.test /var/lib/bind/olimpo.test.dns
sudo named-checkzone 57.168.192.in-addr.arpa /var/lib/bind/192.168.57.dns
```

### 4.2. Resolución DNS desde `web` (`mercurio.olimpo.test`)

El fichero `/etc/resolv.conf` de `mercurio` debe consultar primero a `192.168.57.10`:

```conf
domain olimpo.test
search olimpo.test
nameserver 192.168.57.10
nameserver 10.0.2.3
```

Comprobar resolución:

```bash
dig apolo.olimpo.test +short
dig atenea.olimpo.test +short
```

Ambos deben devolver `mercurio.olimpo.test.` y `192.168.57.11`.

### 4.3. Estado inicial de Apache en `web`

```bash
sudo systemctl status apache2
sudo apache2ctl -S
sudo apache2ctl configtest
```

---

## 5. Configuración del cortafuegos UFW

En Debian 12 se abren explícitamente los puertos TCP `22`, `80` y `443` para evitar depender de perfiles de aplicación de Ubuntu:

```bash
sudo apt-get update
sudo apt-get install -y ufw
sudo ufw allow ssh
sudo ufw allow 80/tcp
sudo ufw allow 443/tcp
sudo ufw --force enable
sudo ufw status verbose
```

La salida debe mostrar `Status: active` con `22/tcp`, `80/tcp` y `443/tcp` en `ALLOW IN`.

---

## 6. Generación del certificado autofirmado con OpenSSL y SAN

### 6.1. Conceptos clave

* **Certificado autofirmado:** firmado por la propia clave privada del servidor en lugar de una CA pública. Cifra el tráfico mediante TLS, pero los navegadores muestran una advertencia de confianza al no reconocer al emisor.
* **SAN (`Subject Alternative Name`):** extensión obligatoria en navegadores modernos para validar el nombre del servidor. Al incluir `*.olimpo.test` y `olimpo.test`, un mismo certificado sirve tanto para `apolo.olimpo.test` como para `atenea.olimpo.test` gracias a **SNI (Server Name Indication)**.
* **`-nodes`:** guarda la clave privada sin contraseña para que Apache pueda arrancar y recargarse sin intervención manual.

### 6.2. Fichero `files/mercurio.olimpo.test/olimpo.cnf`

```ini
[ req ]
default_bits       = 2048
default_keyfile    = /etc/ssl/private/olimpo.test.key
distinguished_name = req_distinguished_name
x509_extensions    = v3_req
prompt             = no

[ req_distinguished_name ]
countryName            = ES
stateOrProvinceName    = Andalucia
localityName           = Granada
organizationName       = Olimpo SA
organizationalUnitName = OlimpoDev
commonName             = *.olimpo.test
emailAddress           = webmaster@olimpo.test

[ v3_req ]
basicConstraints = CA:FALSE
keyUsage         = nonRepudiation, digitalSignature, keyEncipherment
subjectAltName   = @alt_names

[ alt_names ]
DNS.1 = *.olimpo.test
DNS.2 = olimpo.test
```

### 6.3. Generar el certificado y comprobar el SAN

```bash
sudo apt-get install -y openssl ssl-cert

sudo openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
  -keyout /etc/ssl/private/olimpo.test.key \
  -out /etc/ssl/certs/olimpo.test.crt \
  -config /vagrant/files/mercurio.olimpo.test/olimpo.cnf

sudo openssl x509 -in /etc/ssl/certs/olimpo.test.crt -noout -text | grep -A 2 "Subject Alternative Name"
```

Salida esperada:

```text
X509v3 Subject Alternative Name:
    DNS:*.olimpo.test, DNS:olimpo.test
```

---

## 7. Protección de clave privada y certificado

```bash
sudo chown root:ssl-cert /etc/ssl/private/olimpo.test.key
sudo chmod 640 /etc/ssl/private/olimpo.test.key
sudo chown root:root /etc/ssl/certs/olimpo.test.crt
sudo chmod 644 /etc/ssl/certs/olimpo.test.crt
sudo ls -l /etc/ssl/private/olimpo.test.key /etc/ssl/certs/olimpo.test.crt
```

| Archivo | Propietario:Grupo | Permisos | Motivo |
|---|---|---:|---|
| `/etc/ssl/private/olimpo.test.key` | `root:ssl-cert` | `640` (`-rw-r-----`) | Solo `root` y el grupo `ssl-cert` pueden leer la clave privada |
| `/etc/ssl/certs/olimpo.test.crt` | `root:root` | `644` (`-rw-r--r--`) | Certificado público legible por cualquier usuario o servicio |

---

## 8. Configuración de Apache para HTTPS (`mod_ssl` y VirtualHosts `:443`)

### 8.1. Habilitar `mod_ssl`

```bash
sudo a2enmod ssl
```

### 8.2. VirtualHost HTTPS de Apolo (`files/mercurio.olimpo.test/apolo.olimpo.test.ssl.conf`)

```apache
<IfModule mod_ssl.c>
    <VirtualHost *:443>
        ServerAdmin webmaster@olimpo.test
        ServerName apolo.olimpo.test
        DocumentRoot /var/www/apolo.olimpo.test

        ErrorLog ${APACHE_LOG_DIR}/apolo.olimpo.test.error.log
        CustomLog ${APACHE_LOG_DIR}/apolo.olimpo.test.access.log combined

        SSLEngine on
        SSLCertificateFile /etc/ssl/certs/olimpo.test.crt
        SSLCertificateKeyFile /etc/ssl/private/olimpo.test.key

        <Directory /var/www/apolo.olimpo.test>
            SSLRequireSSL
        </Directory>

        ErrorDocument 403 "You do not have permission to access apolo.olimpo.test"
        ErrorDocument 404 /messages/404.html
    </VirtualHost>
</IfModule>
```

### 8.3. VirtualHost HTTPS de Atenea (`files/mercurio.olimpo.test/atenea.olimpo.test.ssl.conf`)

```apache
<IfModule mod_ssl.c>
    <VirtualHost *:443>
        ServerAdmin webmaster@olimpo.test
        ServerName atenea.olimpo.test
        DocumentRoot /var/www/atenea.olimpo.test

        ErrorLog ${APACHE_LOG_DIR}/atenea.olimpo.test.error.log
        CustomLog ${APACHE_LOG_DIR}/atenea.olimpo.test.access.log combined

        SSLEngine on
        SSLCertificateFile /etc/ssl/certs/olimpo.test.crt
        SSLCertificateKeyFile /etc/ssl/private/olimpo.test.key

        <Directory /var/www/atenea.olimpo.test>
            SSLRequireSSL
            Options -Indexes
        </Directory>

        ErrorDocument 403 "You do not have permission to access atenea.olimpo.test"
        ErrorDocument 404 /messages/404.html
    </VirtualHost>
</IfModule>
```

### 8.4. Directivas clave

| Directiva | Función |
|---|---|
| `SSLEngine on` | Activa el cifrado TLS en el VirtualHost |
| `SSLCertificateFile` | Ruta al certificado público X.509 (`/etc/ssl/certs/olimpo.test.crt`) |
| `SSLCertificateKeyFile` | Ruta a la clave privada (`/etc/ssl/private/olimpo.test.key`) |
| `SSLRequireSSL` | Exige conexión SSL/TLS para acceder al directorio |
| `Options -Indexes` | Impide listar el contenido de la carpeta cuando no existe `index.html` (devuelve `403`) |

---

## 9. Redirección automática de HTTP (`80`) a HTTPS (`443`)

### 9.1. Apolo (`files/mercurio.olimpo.test/apolo.olimpo.test.conf`)

```apache
<VirtualHost *:80>
    ServerName apolo.olimpo.test
    Redirect / https://apolo.olimpo.test/
</VirtualHost>
```

### 9.2. Atenea (`files/mercurio.olimpo.test/atenea.olimpo.test.conf`)

```apache
<VirtualHost *:80>
    ServerName atenea.olimpo.test
    Redirect / https://atenea.olimpo.test/
</VirtualHost>
```

### 9.3. Copiar configuraciones, habilitar sitios y recargar Apache

```bash
sudo cp /vagrant/files/mercurio.olimpo.test/*.conf /etc/apache2/sites-available/
sudo a2ensite apolo.olimpo.test.conf apolo.olimpo.test.ssl.conf
sudo a2ensite atenea.olimpo.test.conf atenea.olimpo.test.ssl.conf
sudo apache2ctl configtest
sudo systemctl reload apache2
```

---

## 10. Validación con `curl`, Hurl y navegador

### 10.1. Pruebas desde terminal (`mercurio`)

```bash
# Redirección HTTP -> HTTPS (debe devolver HTTP/1.1 302 Found y Location: https://...)
curl -I http://apolo.olimpo.test/
curl -I http://atenea.olimpo.test/

# Seguir la redirección hasta destino HTTPS (-k acepta autofirmado, -L sigue Location)
curl -IkL [http://apolo.olimpo.test/apolo.html](http://apolo.olimpo.test/apolo.html)
curl -IkL [http://atenea.olimpo.test/atenea.html](http://atenea.olimpo.test/atenea.html)

# Comprobación directa sobre HTTPS
curl -Ik https://apolo.olimpo.test/
curl -Ik https://atenea.olimpo.test/
```

### 10.2. Batería de pruebas `weblab-3.hurl`

```hurl
# 1. HTTP to HTTPS redirect on apolo.olimpo.test
GET http://apolo.olimpo.test/
HTTP 302
[Asserts]
header "Location" == "https://apolo.olimpo.test/"

# 2. HTTP to HTTPS redirect on atenea.olimpo.test
GET http://atenea.olimpo.test/
HTTP 302
[Asserts]
header "Location" == "https://atenea.olimpo.test/"

# 3. Direct HTTPS access to apolo.olimpo.test directory index
GET https://apolo.olimpo.test/
HTTP 200
[Asserts]
body contains "apolo.html"
body contains "apolo1.txt"

# 4. Direct HTTPS access to apolo.html
GET [https://apolo.olimpo.test/apolo.html](https://apolo.olimpo.test/apolo.html)
HTTP 200
[Asserts]
body contains "Apolo"

# 5. Direct HTTPS access to atenea.olimpo.test root (403 Forbidden due to -Indexes)
GET https://atenea.olimpo.test/
HTTP 403
[Asserts]
body contains "You do not have permission to access atenea.olimpo.test"

# 6. Direct HTTPS access to atenea.html
GET [https://atenea.olimpo.test/atenea.html](https://atenea.olimpo.test/atenea.html)
HTTP 200
[Asserts]
body contains "Atenea"

# 7. Custom 404 page over HTTPS on apolo
GET [https://apolo.olimpo.test/nonexistent-page.html](https://apolo.olimpo.test/nonexistent-page.html)
HTTP 404
[Asserts]
body contains "404"

# 8. Custom 404 page over HTTPS on atenea
GET [https://atenea.olimpo.test/nonexistent-page.html](https://atenea.olimpo.test/nonexistent-page.html)
HTTP 404
[Asserts]
body contains "404"
```

Ejecución en PowerShell (Windows):

```powershell
hurl --test --insecure weblab-3.hurl
```

### 10.3. Comprobación desde navegador en Windows

1. Añadir la resolución temporal al archivo `C:\Windows\System32\drivers\etc\hosts` (en PowerShell como Administrador):
   ```powershell
   Add-Content -Path "$env:SystemRoot\System32\drivers\etc\hosts" -Value "`n192.168.57.11 apolo.olimpo.test atenea.olimpo.test"
   ```
2. Abrir `https://apolo.olimpo.test` y `https://atenea.olimpo.test/atenea.html`.
3. Aceptar la advertencia de seguridad por certificado autofirmado (*Configuración avanzada $\rightarrow$ Continuar*).
4. Eliminar la línea añadida en `hosts` al terminar la práctica o el examen.

---

## 11. Automatización completa (`apache2-provision.sh`)

```bash
#
# Install and configure UFW firewall (SSH, HTTP, and HTTPS) and SSL tools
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

---

## 12. Diagnóstico rápido de errores

| Síntoma / Error | Causa habitual | Solución inmediata |
|---|---|---|
| `curl: (6) Could not resolve host` en `web` | DHCP sobrescribió `/etc/resolv.conf` o `bind9` está parado en `dns` | En `web`: `sudo cp /vagrant/files/mercurio.olimpo.test/resolv.conf /etc/resolv.conf`. Si `dig @192.168.57.10` da `connection refused`, ejecutar `vagrant provision dns` en Windows |
| `DNS_PROBE_FINISHED_NXDOMAIN` en el navegador de Windows | Windows no consulta el DNS de Vagrant o Chrome usa DNS seguro | Añadir `192.168.57.11 apolo.olimpo.test atenea.olimpo.test` a `C:\Windows\System32\drivers\etc\hosts` y desactivar *Usar DNS seguro* en Chrome si persiste |
| `Can't open "olimpo.cnf" for reading` | Ruta relativa incorrecta o finales de línea CRLF | Usar ruta completa `/vagrant/files/mercurio.olimpo.test/olimpo.cnf` y guardar el archivo en **LF** |
| `apache2ctl configtest` falla por certificado inexistente | Se activó `.ssl.conf` antes de crear `.crt` y `.key` | Ejecutar primero `openssl req -x509 ...` y después `apache2ctl configtest` |
| `ufw allow "Apache Full"` falla | Perfil de aplicación inexistente en Debian 12 | Abrir puertos explícitos: `sudo ufw allow 80/tcp` y `sudo ufw allow 443/tcp` |
| Advertencia «La conexión no es privada» en el navegador | Certificado autofirmado no emitido por CA pública | Comportamiento normal en laboratorio: verificar que el certificado es `*.olimpo.test` y aceptar el riesgo |

---

## 13. Chuleta de comandos por máquina

### En Windows (PowerShell)

```powershell
vagrant validate
vagrant up
vagrant status
vagrant provision web
vagrant destroy -f
hurl --test --insecure weblab-3.hurl
```

### En `dns` (`ns1.olimpo.test`)

```bash
sudo systemctl status named
sudo named-checkconf
sudo named-checkzone olimpo.test /var/lib/bind/olimpo.test.dns
sudo named-checkzone 57.168.192.in-addr.arpa /var/lib/bind/192.168.57.dns
```

### En `web` (`mercurio.olimpo.test`)

```bash
# UFW
sudo ufw status verbose

# Certificado y permisos
sudo openssl x509 -in /etc/ssl/certs/olimpo.test.crt -noout -text | grep -A 2 "Subject Alternative Name"
sudo ls -l /etc/ssl/private/olimpo.test.key /etc/ssl/certs/olimpo.test.crt

# Apache
sudo apache2ctl configtest
sudo apache2ctl -S
sudo systemctl reload apache2

# Pruebas HTTP/HTTPS
curl -I http://apolo.olimpo.test/
curl -I http://atenea.olimpo.test/
curl -Ik https://apolo.olimpo.test/
curl -Ik https://atenea.olimpo.test/
```
