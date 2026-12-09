#!/bin/bash 
stamp=$(date +%Y-%m-%d)
tar -czf ~/backups/scripts_$stamp.tar.gz ~/scripts

find ~/backups -name "scripts_*.tar.gz" -mtime +7 -delete
