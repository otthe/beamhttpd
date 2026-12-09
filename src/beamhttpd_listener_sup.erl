-module(beamhttpd_listener_sup).
-behaviour(supervisor).

-export([
    start_link/0,
    init/1
]).

-define(SERVER, ?MODULE).

start_link() ->
    supervisor:start_link({local, ?SERVER}, ?MODULE, []).

init([]) ->
    SupFlags = #{
        strategy => one_for_one,
        intensity => 5,
        period => 10
    },
    %% One beamhttpd_listener per port. For now the port comes from
    %% the application env; later this list should be built from the
    %% `listen` directives in the parsed config (beamhttpd_config).
    {ok, Port} = application:get_env(beamhttpd, port),
    ChildSpecs = [
        #{
            id => {beamhttpd_listener, Port},
            start => {beamhttpd_listener, start_link,
                      [#{port => Port, transport => tcp}]},
            restart => permanent,
            shutdown => 5000,
            type => worker,
            modules => [beamhttpd_listener]
        }
    ],
    {ok, {SupFlags, ChildSpecs}}.
