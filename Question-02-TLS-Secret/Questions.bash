# Question 02 - TLS Secret
#
# The Deployment "web" in namespace "secure-web" cannot start because the
# TLS secret it references does not exist yet.
#
# Create a TLS secret named "web-tls" in namespace "secure-web" using
#   certificate: /opt/course/2/web.crt
#   key:         /opt/course/2/web.key
#
# Afterwards the Deployment's Pod must be Running.
