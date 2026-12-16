#!/usr/bin/env bash

set -ue

brew update
bash "$(dirname "${BASH_SOURCE[0]}")/brewfile.sh" --upgrade
