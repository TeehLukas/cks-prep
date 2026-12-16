# Question 11 - SBOM / SPDX with bom
#
# The Deployment "alpine" in namespace "alpine" runs 3 containers that use
# different versions of the alpine image.
#
# 1. Find out which of these alpine images contains the package
#    libcrypto3 in version 3.1.4-r5.
# 2. Use the "bom" tool to create an SPDX document for exactly that image
#    and save it as /opt/course/11/alpine.spdx
# 3. Remove the container that uses this image from the Deployment.
#    The other containers must stay unchanged.
