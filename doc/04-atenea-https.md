# 4. Configuring HTTPS and HTTP Redirection for `atenea.olimpo.test`

## 4.1. HTTPS Virtual Host and Port 80 Redirection

Using the same wildcard certificate (`*.olimpo.test`) via Server Name Indication (SNI), we configure `atenea.olimpo.test` to enforce HTTPS on port `443` while preserving its directory listing restriction (`Options -Indexes`) and custom error pages.

**File (`files/mercurio.olimpo.test/atenea.olimpo.test.ssl.conf`):**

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

We also update `files/mercurio.olimpo.test/atenea.olimpo.test.conf` so that all HTTP traffic on port `80` redirects to `https://atenea.olimpo.test/`.

**File (`files/mercurio.olimpo.test/atenea.olimpo.test.conf`):**

```apache
<VirtualHost *:80>
    ServerName atenea.olimpo.test
    Redirect / https://atenea.olimpo.test/
</VirtualHost>
```

**Command:**

```bash
sudo cp /vagrant/files/mercurio.olimpo.test/atenea.olimpo.test.conf /etc/apache2/sites-available/
sudo cp /vagrant/files/mercurio.olimpo.test/atenea.olimpo.test.ssl.conf /etc/apache2/sites-available/
sudo a2ensite atenea.olimpo.test.ssl.conf
sudo apache2ctl configtest
sudo systemctl reload apache2
```

**Output:**

![HTTPS Virtual Host and Port 80 Redirection](img/04-atenea-http-redirect.png)

---

## 4.2. Verifying `atenea.olimpo.test` over HTTPS and Redirects

We verify that `http://atenea.olimpo.test/atenea.html` redirects to HTTPS and serves the page with status `200 OK`, while `https://atenea.olimpo.test/` continues to return the custom `403 Forbidden` message because directory indexing is disabled.

**Command:**

```bash
curl -IkL http://atenea.olimpo.test/atenea.html
curl -Ik https://atenea.olimpo.test/
```

**Output:**

```text
# Paste your actual output here
```

![atenea.olimpo.test loaded over HTTPS in the browser (1)](img/04-atenea-https-ok1.png)

![atenea.olimpo.test loaded over HTTPS in the browser (2)](img/04-atenea-https-ok2.png)

![HTTP to HTTPS redirection check for atenea.olimpo.test (1)](img/04-atenea-redirect1.png)

![HTTP to HTTPS redirection check for atenea.olimpo.test (2)](img/04-atenea-redirect2.png)