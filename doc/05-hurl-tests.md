# 5. Automated Verification with HURL

## 5.1. HURL Test Suite (`weblab-3.hurl`)

To automatically test both virtual hosts (`apolo.olimpo.test` and `atenea.olimpo.test`), we created `weblab-3.hurl` covering eight HTTP and HTTPS assertions:

| # | Request | Expected Status | Assertion |
|---|---|---|---|
| 1 | `GET http://apolo.olimpo.test/` | `302 Found` | `Location == "https://apolo.olimpo.test/"` |
| 2 | `GET https://apolo.olimpo.test/` | `200 OK` | Body contains `"apolo.html"` |
| 3 | `GET https://apolo.olimpo.test/apolo.html` | `200 OK` | Body contains `"Apolo"` |
| 4 | `GET https://apolo.olimpo.test/nonexistent.html` | `404 Not Found` | Body contains `"Resource not found on apolo.olimpo.test"` |
| 5 | `GET http://atenea.olimpo.test/` | `302 Found` | `Location == "https://atenea.olimpo.test/"` |
| 6 | `GET https://atenea.olimpo.test/` | `403 Forbidden` | Body contains `"You do not have permission to access atenea.olimpo.test"` |
| 7 | `GET https://atenea.olimpo.test/atenea.html` | `200 OK` | Body contains `"Atenea site"` |
| 8 | `GET https://atenea.olimpo.test/nonexistent.html` | `404 Not Found` | Body contains `"Resource not found on atenea.olimpo.test"` |

**File (`weblab-3.hurl`):**

```hurl
GET [http://apolo.olimpo.test/](http://apolo.olimpo.test/)
HTTP 302
[Asserts]
header "Location" == "[https://apolo.olimpo.test/](https://apolo.olimpo.test/)"

GET [https://apolo.olimpo.test/](https://apolo.olimpo.test/)
HTTP 200
[Asserts]
body contains "apolo.html"

GET [https://apolo.olimpo.test/apolo.html](https://apolo.olimpo.test/apolo.html)
HTTP 200
[Asserts]
body contains "Apolo"

GET [https://apolo.olimpo.test/nonexistent.html](https://apolo.olimpo.test/nonexistent.html)
HTTP 404
[Asserts]
body contains "Resource not found on apolo.olimpo.test"

GET [http://atenea.olimpo.test/](http://atenea.olimpo.test/)
HTTP 302
[Asserts]
header "Location" == "[https://atenea.olimpo.test/](https://atenea.olimpo.test/)"

GET [https://atenea.olimpo.test/](https://atenea.olimpo.test/)
HTTP 403
[Asserts]
body contains "You do not have permission to access atenea.olimpo.test"

GET [https://atenea.olimpo.test/atenea.html](https://atenea.olimpo.test/atenea.html)
HTTP 200
[Asserts]
body contains "Atenea site"

GET [https://atenea.olimpo.test/nonexistent.html](https://atenea.olimpo.test/nonexistent.html)
HTTP 404
[Asserts]
body contains "Resource not found on atenea.olimpo.test"
```

---

## 5.2. Executing the HURL Suite

Because the certificate is self-signed and not issued by a public Certificate Authority, HURL is executed with the `--insecure` flag so it trusts the certificate during testing.

**Command:**

```bash
hurl --test --insecure weblab-3.hurl
```

**Output:**

![HURL test suite execution results](img/05-hurl-results.png)

All 8 requests and assertions passed, confirming that HTTP-to-HTTPS redirection, TLS encryption, and site-specific rules work properly on both virtual hosts.