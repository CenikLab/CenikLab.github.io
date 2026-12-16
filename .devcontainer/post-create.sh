#!/bin/sh
set -eu

bundle install
npm ci
npm run build
