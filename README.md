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

Development
-----

### Auto-reload on save

[rebar3_auto](https://github.com/tsloughter/rebar3_auto) starts a shell,
watches `src/`, recompiles on every save and hot-loads the changed modules.

1. On Linux, install `inotify-tools` (e.g. `sudo apt install inotify-tools`).
   macOS needs nothing extra.
2. Add the plugin to your **user** rebar3 config,
   `~/.config/rebar3/rebar.config` (not this project's `rebar.config`:
   rebar3 unloads project plugins on every compile, which breaks the watcher):

   ```erlang
   {plugins, [rebar3_auto]}.
   ```

3. Start the server with:

       $ rebar3 auto

Without the plugin, run `r3:compile().` inside `rebar3 shell` after editing.

Hot-loading swaps code but does not rerun `init/1`. After changing startup
logic (for example how the listener opens its socket), restart the app from
the shell:

```erlang
application:stop(beamhttpd), application:start(beamhttpd).
```
