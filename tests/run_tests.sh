#!/bin/sh
cd "$(dirname "$0")/.."
nvim --headless -u NONE -l tests/test_complete.lua
