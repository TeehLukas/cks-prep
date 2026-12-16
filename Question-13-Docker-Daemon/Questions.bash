# Question 13 - Secure the Docker daemon
#
# Docker is installed on node node01 (ssh node01, sudo -i).
#
# 1. Remove the user "developer" from the group "docker".
#    Do not remove the user from any other group.
# 2. Reconfigure the Docker daemon so that the socket /var/run/docker.sock
#    is owned by user root and group root.
# 3. Reconfigure the Docker daemon so that it does not listen on any TCP port.
#
# Make sure Docker is running afterwards.
