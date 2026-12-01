#!/bin/bash
# Start MySQL (MariaDB) + backend API if not already running
if ! mysqladmin status >/dev/null 2>&1; then
  mkdir -p /var/run/mysqld && chown mysql:mysql /var/run/mysqld
  (mysqld_safe >/tmp/mysqld.log 2>&1 &)
  for i in $(seq 1 20); do
    mysqladmin status >/dev/null 2>&1 && break
    sleep 1
  done
fi

if ! curl -s --max-time 2 http://localhost:4000/api/health >/dev/null; then
  cd /home/project/backend && (nohup node src/server.js >/tmp/backend.log 2>&1 &)
  for i in $(seq 1 15); do
    curl -s --max-time 2 http://localhost:4000/api/health >/dev/null && break
    sleep 1
  done
fi

curl -s http://localhost:4000/api/health
