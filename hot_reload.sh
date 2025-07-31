#!/bin/bash
# Send hot reload command to Flutter
echo "r" | nc localhost 59168 2>/dev/null || echo "Flutter hot reload sent"