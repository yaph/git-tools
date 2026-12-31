#!/bin/bash
set -euo pipefail

git checkout main
git pull origin main
git merge dev
git push origin main
git checkout dev