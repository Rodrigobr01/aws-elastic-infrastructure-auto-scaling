#!/bin/bash
# Exemplo independente para Amazon Linux 2023; não executado no laboratório.
set -euo pipefail
dnf install -y httpd php
printf '%s\n' '<?php echo "Web server ready"; ?>' > /var/www/html/index.php
systemctl enable --now httpd
