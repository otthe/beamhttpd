%%%-------------------------------------------------------------------
%% @doc
%% Connection supervisor. Parent of every beamhttpd_conn process.
%%
%% Children are temporary: a crashed connection is never restarted,
%% the client simply reconnects. Supervising them still matters so
%% that shutdown is orderly and connections show up in observer.
%% @end
%%%-------------------------------------------------------------------

-module(beamhttpd_conn_sup).

-behaviour(supervisor).

-export([
    start_link/0,
    start_conn/1
]).

-export([
    init/1
]).

-define(SERVER, ?MODULE).

start_link() ->
    supervisor:start_link({local, ?SERVER}, ?MODULE, []).

%% Called by an acceptor right after accept/2 succeeds.
-spec start_conn(beamhttpd_socket:socket()) -> {ok, pid()} | {error, term()}.
start_conn(Socket) ->
    supervisor:start_child(?SERVER, [Socket]).

init([]) ->
    SupFlags = #{
        strategy => simple_one_for_one,
        intensity => 0,
        period => 1
    },
    ChildSpecs = [
        #{
            id => beamhttpd_conn,
            start => {beamhttpd_conn, start_link, []},
            restart => temporary,
            shutdown => 5000,
            type => worker,
            modules => [beamhttpd_conn]
        }
    ],
    {ok, {SupFlags, ChildSpecs}}.
