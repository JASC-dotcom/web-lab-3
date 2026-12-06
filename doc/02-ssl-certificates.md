# 2. Self-Signed SSL Certificate Generation and Key Security

## 2.1. OpenSSL Configuration with Subject Alternative Names (`olimpo.cnf`)

To avoid interactive prompts and ensure modern browsers recognize the certificate for both `apolo.olimpo.test` and `atenea.olimpo.test`, we create an OpenSSL configuration file (`files/mercurio.olimpo.test/olimpo.cnf`) that includes the **Subject Alternative Name (SAN)** extension for `*.olimpo.test` and `olimpo.test`.

**File (`files/mercurio.olimpo.test/olimpo.cnf`):**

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

---

## 2.2. Generating the Self-Signed X.509 Certificate

Using `openssl req -x509`, we generate a 2048-bit RSA private key and a self-signed certificate valid for 365 days. The `-nodes` option omits a passphrase so Apache can start or reload automatically without manual intervention.

**Command:**

```bash
sudo openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
  -keyout /etc/ssl/private/olimpo.test.key \
  -out /etc/ssl/certs/olimpo.test.crt \
  -config /vagrant/files/mercurio.olimpo.test/olimpo.cnf

sudo openssl x509 -in /etc/ssl/certs/olimpo.test.crt -noout -text | grep -A 2 "Subject Alternative Name"
```

**Output:**

![Certificate generation and SAN verification](img/02-openssl-san.png)

The certificate inspection confirms that `X509v3 Subject Alternative Name` includes both `DNS:*.olimpo.test` and `DNS:olimpo.test`.

---

## 2.3. Securing the Private Key and Certificate Files

Because the private key decrypts all TLS traffic sent to the server, it must be protected against unauthorized local users. We assign ownership of `/etc/ssl/private/olimpo.test.key` to `root:ssl-cert` with `0640` permissions, while the public certificate `/etc/ssl/certs/olimpo.test.crt` is owned by `root:root` with `0644` permissions.

**Command:**

```bash
sudo chown root:ssl-cert /etc/ssl/private/olimpo.test.key
sudo chmod 640 /etc/ssl/private/olimpo.test.key
sudo chown root:root /etc/ssl/certs/olimpo.test.crt
sudo chmod 644 /etc/ssl/certs/olimpo.test.crt
sudo ls -l /etc/ssl/private/olimpo.test.key /etc/ssl/certs/olimpo.test.crt
```

**Output:**

![Permissions of SSL private key and public certificate](img/02-ssl-permissions.png)