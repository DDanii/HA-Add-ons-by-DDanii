#!/usr/bin/bashio
#write your custom commands befor the exec command


exec /sbin/tini -- docker-entrypoint.sh thingport-run.sh
