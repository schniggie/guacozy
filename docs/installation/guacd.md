guacd is the Guacamole daemon component which does the heavy lifting of connecting to VNC/RDP/SSH

Sometime you will want do have several guacd servers
 (e.g. if you have several customers - you can install guacd in customers network 
 and connection to guacd is the only connection needed from your network. 
 On the customer's side you will need firewall rules from guacd to other servers using VNC/RDP/SSH)

When using docker-compose - add a guacd service in your stack
```
  guacd:
    image: guacamole/guacd:1.6.0
    restart: always
    mem_limit: 1g
    healthcheck:
      test: ["CMD", "nc", "-z", "127.0.0.1", "4822"]
      interval: 30s
      timeout: 5s
      retries: 3
      start_period: 10s
```

The memory cap is 1 GB. Raise `mem_limit` if many desktops are open at once. The health check is the one already built into `guacamole/guacd:1.6.0`: `nc` is in that image and guacd listens on port 4822.
When running in docker-compose you do not have to expose port, as other containers will have access to it under DNS name `guacd` 

Or if you want to run it in a different host - you can run it as a standalone container
```
docker run --name guacdlocal --restart always -d -p 4822:4822 guacamole/guacd:1.6.0
```

Pin `guacamole/guacd:1.6.0`. Do not use the `latest` tag.

The browser client in this tree stays on `guacamole-common-js` 1.5.0, the last package Apache published. guacd 1.6 still speaks that protocol. The Python tunnel stays on `pyguacamole` 0.11, the last release on PyPI.

List of alternative docker images with guacd  
[Glyptodon guacd](https://hub.docker.com/r/glyptodon/guacd)   
[Official guacamole guacd](https://hub.docker.com/r/guacamole/guacd)   
[Linuxserver guacd](https://hub.docker.com/r/linuxserver/guacd)  