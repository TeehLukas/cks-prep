# Solution 13   (manually: ssh node01 ; sudo -i ; then the commands below)
ssh node01 'bash -s' <<'EOS'
# 1. group membership
gpasswd -d developer docker            # or: deluser developer docker
id developer

# 2. socket group -> root
systemctl cat docker.socket            # shows the unit file location + SocketGroup=docker
UNIT=$(systemctl show -p FragmentPath docker.socket | cut -d= -f2)   # e.g. /usr/lib/systemd/system/docker.socket
sed -i 's/^SocketGroup=docker/SocketGroup=root/' "$UNIT"             # (or: systemctl edit docker.socket)

# 3. no TCP: remove "-H tcp://0.0.0.0:2375" from the ExecStart line
systemctl cat docker.service           # the extra -H is in /etc/systemd/system/docker.service.d/override.conf
sed -i 's# -H tcp://0.0.0.0:2375##' /etc/systemd/system/docker.service.d/override.conf
# (also check /etc/docker/daemon.json for a "hosts" entry)

systemctl daemon-reload
systemctl stop docker.service docker.socket
systemctl start docker.socket docker.service

ls -l /var/run/docker.sock             # srw-rw---- root root
ss -ltnp | grep dockerd                # nothing
EOS
