%%%-------------------------------------------------------------------
%% @doc beamhttpd public API
%% @end
%%%-------------------------------------------------------------------

-module(beamhttpd_app).

-behaviour(application).

-export([start/2, stop/1]).

start(_StartType, _StartArgs) ->
    beamhttpd_sup:start_link().

stop(_State) ->
    ok.

%% internal functions
