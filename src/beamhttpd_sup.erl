%%%-------------------------------------------------------------------
%% @doc beamhttpd top level supervisor.
%% @end
%%%-------------------------------------------------------------------

-module(beamhttpd_sup).

-behaviour(supervisor).

-export([start_link/0]).

-export([init/1]).

-define(SERVER, ?MODULE).

start_link() ->
    supervisor:start_link({local, ?SERVER}, ?MODULE, []).

%% sup_flags() = #{strategy => strategy(),         % optional
%%                 intensity => non_neg_integer(), % optional
%%                 period => pos_integer()}        % optional
%% child_spec() = #{id => child_id(),       % mandatory
%%                  start => mfargs(),      % mandatory
%%                  restart => restart(),   % optional
%%                  shutdown => shutdown(), % optional
%%                  type => worker(),       % optional
%%                  modules => modules()}   % optional
% init([]) ->
%     SupFlags = #{
%         strategy => one_for_all,
%         intensity => 0,
%         period => 1
%     },
%     ChildSpecs = [],
%     {ok, {SupFlags, ChildSpecs}}.


init([]) ->
    SupFlags = #{
        strategy => one_for_one,
        intensity => 5,
        period => 10
    },

    ChildSpecs = [
        #{
            id => beamhttpd_config,
            start => {beamhttpd_config, start_link, []},
            restart => permanent,
            shutdown => 5000,
            type => worker,
            modules => [beamhttpd_config]
        },
        #{
            id => beamhttpd_logger,
            start => {beamhttpd_logger, start_link, []},
            restart => permanent,
            shutdown => 5000,
            type => worker,
            modules => [beamhttpd_logger]
        },
        %% Must start before beamhttpd_listener_sup: acceptors start
        %% connections under it as soon as they accept a client.
        #{
            id => beamhttpd_conn_sup,
            start => {beamhttpd_conn_sup, start_link, []},
            restart => permanent,
            shutdown => infinity,
            type => supervisor,
            modules => [beamhttpd_conn_sup]
        },
        #{
            id => beamhttpd_listener_sup,
            start => {beamhttpd_listener_sup, start_link, []},
            restart => permanent,
            shutdown => infinity,
            type => supervisor,
            modules => [beamhttpd_listener_sup]
        }
    ],
    {ok, {SupFlags, ChildSpecs}}.

%% internal functions
