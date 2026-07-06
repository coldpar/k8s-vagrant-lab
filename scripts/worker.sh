#!/bin/bash
set -e

# Wait for the join script from the control plane
while [ ! -f /vagrant/join.sh ]; do sleep 5; done
bash /vagrant/join.sh