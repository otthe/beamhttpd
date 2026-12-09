
%%%-------------------------------------------------------------------
%% @doc
%% BeamHTTPD OTP application module.
%%
%% Responsible for application lifecycle management:
%%   - Application startup
%%   - Top-level supervisor initialization
%%   - Application shutdown
%%
%% @end
%%%-------------------------------------------------------------------

-module(beamhttpd_app).

-behaviour(application).

%% OTP application callbacks
-export([
    start/2,
    stop/1
]).

%%%===================================================================
%%% OTP application callbacks
%%%===================================================================

%%--------------------------------------------------------------------
%% @doc
%% Called by the Erlang application controller when BeamHTTPD starts.
%%
%% StartType:
%%   normal       - Normal application startup
%%   {takeover, Node} - Application takeover
%%   {failover, Node} - Application failover
%%
%% Args:
%%   Application arguments from the .app file or application:start/2.
%%
%% @end
%%--------------------------------------------------------------------

start(StartType, _Args) ->
    logger:info(
        "BeamHTTPD starting (type: ~p)",
        [StartType]
    ),

    case beamhttpd_sup:start_link() of
        {ok, Pid} ->
            logger:info(
                "BeamHTTPD started successfully (supervisor: ~p)",
                [Pid]
            ),
            {ok, Pid};%%%-------------------------------------------------------------------
% %% @doc beamhttpd public API
% %% @end
% %%%-------------------------------------------------------------------

% -module(beamhttpd_app).

% -behaviour(application).

% -export([start/2, stop/1]).

% start(_StartType, _StartArgs) ->
%     beamhttpd_sup:start_link().

% stop(_State) ->
%     ok.

% %% internal functions


        {error, Reason} ->
            logger:error(
                "BeamHTTPD startup failed: ~p",
                [Reason]
            ),
            {error, Reason}
    end.


%%--------------------------------------------------------------------
%% @doc
%% Called by the Erlang application controller when BeamHTTPD stops.
%%
%% State:
%%   State returned from start/2.
%%
%% @end
%%--------------------------------------------------------------------

stop(State) ->
    logger:info("BeamHTTPD stopping (state: ~p)", [State]),
    ok.

%%%===================================================================
%%% Internal functions
%%%===================================================================






% %%%-------------------------------------------------------------------
% %% @doc beamhttpd public API
% %% @end
% %%%-------------------------------------------------------------------

% -module(beamhttpd_app).

% -behaviour(application).

% -export([start/2, stop/1]).

% start(_StartType, _StartArgs) ->
%     beamhttpd_sup:start_link().

% stop(_State) ->
%     ok.

% %% internal functions
