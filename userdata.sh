#!/bin/bash
dnf update -y
dnf install -y httpd
systemctl start httpd
systemctl enable httpd

cat <<EOF > /var/www/html/index.html
<h1>High-Availability AWS Web App</h1>
<p><b>Served by Host:</b> $(hostname -f)</p>
EOF
