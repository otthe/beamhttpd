beamhttpd
=====

Ideas
-----
1. Runtime configuration reloading (Aim for zero downtime)
2. Caching through mnesia?

```
beamhttpd reload
```

Architecture
-----
```
Process per connection	
  + Efficient state reuse	
  - Connection state becomes more complex
```

Components
-----
```
Core
- TCP/TLS
- HTTP parser
- Connection handling
- Response generation
Server
- Virtual hosts
- Routing
- Static files
- Configuration
- Access logging
Extensions
- FastCGI
- Reverse proxy
- Authentication
- Compression
- Custom Erlang handlers
```

Examples:
----
```
# Install
beamhttpd install

# Validate configuration
beamhttpd -t

# Start
beamhttpd start

# Reload configuration
beamhttpd reload

# Display status
beamhttpd status

server {
    listen 80;
    server_name example.com;

    root /var/www/example;
    index index.html;

    access_log /var/log/beamhttpd/access.log;
    error_log /var/log/beamhttpd/error.log;
}
```

Build
-----

    $ rebar3 compile
