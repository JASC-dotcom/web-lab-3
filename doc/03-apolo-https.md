# 3. Configuring HTTPS and HTTP Redirection for `apolo.olimpo.test`

## 3.1. Creating the HTTPS Virtual Host (`apolo.olimpo.test.ssl.conf`)

We create `files/mercurio.olimpo.test/apolo.olimpo.test.ssl.conf` to serve `apolo.olimpo.test` on port `443` with `SSLEngine on`, referencing our certificate and private key, and enforcing encrypted connections inside `/var/www/apolo.olimpo.test` via `SSLRequireSSL`.

**File (`files/mercurio.olimpo.test/apolo.olimpo.test.ssl.conf`):**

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

We copy the file to `/etc/apache2/sites-available/`, enable the site, verify the configuration syntax, and reload Apache.

**Command:**

```bash
sudo cp /vagrant/files/mercurio.olimpo.test/apolo.olimpo.test.ssl.conf /etc/apache2/sites-available/
sudo a2ensite apolo.olimpo.test.ssl.conf
sudo apache2ctl configtest
sudo systemctl reload apache2
```

**Output:**

![Apolo ssl config](img/03-apolo-ssl.png)

### 3.1.1. Browser Verification of Self-Signed Certificate

When opening `https://apolo.olimpo.test` in a browser, a security warning appears because the certificate is self-signed rather than issued by a public Certificate Authority (CA).

![Browser security warning for self-signed certificate](img/03-apolo-cert-warning.png)

After accepting the security exception, the browser establishes an encrypted HTTPS connection and displays the directory listing of `apolo.olimpo.test`.

![apolo.olimpo.test loaded over HTTPS](img/03-apolo-https-ok.png)

---

## 3.2. Redirecting HTTP to HTTPS (`apolo.olimpo.test.conf`)

To ensure all unencrypted requests on port `80` are automatically upgraded to HTTPS, we update `files/mercurio.olimpo.test/apolo.olimpo.test.conf` with a `Redirect` directive pointing to `https://apolo.olimpo.test/`.

**File (`files/mercurio.olimpo.test/apolo.olimpo.test.conf`):**

```apache
<VirtualHost *:80>
    ServerName apolo.olimpo.test
    Redirect / https://apolo.olimpo.test/
</VirtualHost>
```

**Command:**

```bash
sudo cp /vagrant/files/mercurio.olimpo.test/apolo.olimpo.test.conf /etc/apache2/sites-available/
sudo apache2ctl configtest
sudo systemctl reload apache2
curl -I http://apolo.olimpo.test/
```

**Output:**

![HTTP to HTTPS redirection verification for apolo.olimpo.test (1)](img/03-apolo-redirect1.png)

![HTTP to HTTPS redirection verification for apolo.olimpo.test (2)](img/03-apolo-redirect2.png)

Requests to `http://apolo.olimpo.test/` now receive an `HTTP/1.1 302 Found` response with `Location: https://apolo.olimpo.test/`, automatically redirecting clients to the secure site.