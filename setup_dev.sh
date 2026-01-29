#!/usr/bin/env bash
set -e

echo "Shopzen: local setup helper"
echo "This script will: (1) show recommended OS packages, (2) run bundle install, (3) rebuild native extensions, (4) install yarn deps, (5) create rails binstubs."

# Detect distro (simple)
if [ -f /etc/os-release ]; then
  . /etc/os-release
  echo "Detected OS: $NAME $VERSION"
else
  echo "OS not detected (non-linux), continuing..."
fi

echo
echo "If you are on Ubuntu/WSL run these (as root):"
echo "  sudo apt update && sudo apt install -y build-essential libpq-dev nodejs yarn imagemagick libvips-dev pkg-config libxml2-dev libssl-dev zlib1g-dev libxml2-dev libxslt1-dev"
echo
read -p "Have you installed the OS packages above (y/N)? " confirm
if [ "$confirm" != "y" ] && [ "$confirm" != "Y" ]; then
  echo "Please install OS packages first and re-run this script. Exiting."
  exit 1
fi

echo "Setting bundler path to vendor/bundle"
bundle config set --local path 'vendor/bundle'

echo "Installing gems..."
bundle install --jobs 4 --retry 3

echo "Rebuilding native extensions..."
bundle pristine --all || echo "bundle pristine failed for some gems; you may need to run gem pristine <gem> --version <v>"

echo "Installing JS dependencies..."
yarn install --check-files || yarn install || true

echo "Creating binstubs (rails, puma, rake)..."
bundle binstubs rails puma rake --force || true

echo
echo "Local setup is mostly complete."
echo "Now run:"
echo "  bundle exec rails db:create db:schema:load db:seed"
echo "  bundle exec rails server -b 0.0.0.0"
echo