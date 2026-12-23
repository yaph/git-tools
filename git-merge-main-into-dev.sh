#!/bin/bash
set -euo pipefail

git checkout dev
git pull origin dev
git merge main
git push origin dev
