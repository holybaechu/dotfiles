#!/bin/bash
set -euo pipefail

# usermod, because chsh asks for the password again. Takes effect at the
# next login.
sudo usermod -s /usr/bin/fish "$USER"
