# 7. Final Deployment Validation from Scratch

## 7.1. Rebuilding the Environment

To verify that DNS, UFW, certificate generation, HTTPS VirtualHosts, and HTTP redirects deploy cleanly without any manual steps, both virtual machines were destroyed and recreated from scratch.

**Command:**

```bash
vagrant destroy -f
```

**Output:**

![Vagrant destroy](img/07-vagrant-destroy.png)

**Command:**

```bash
vagrant up
```

**Output:**

![Clean deployment from scratch](img/07-vagrant-up-final.png)

---

## 7.2. End-to-End Verification

Immediately after `vagrant up` completed, we ran the HURL test suite from the host and checked UFW and Apache status on `mercurio`.

**Command:**

```bash
hurl --test --insecure weblab-3.hurl
vagrant ssh web -c "sudo ufw status && sudo apache2ctl configtest"
```

**Output:**

![hurl](img/07-final.png)

The clean deployment passed all checks automatically: UFW is active with ports `22`, `80`, and `443` open, Apache reports `Syntax OK`, and all 8 HURL tests pass without errors.