%%%-------------------------------------------------------------------
%% @doc
%% Owns one listening socket and its pool of acceptors.
%%
%% One beamhttpd_listener runs per `listen` directive (port). It is
%% started by beamhttpd_listener_sup.
%%
%% Flow:
%%   init/1      -> open listening socket (see comment below)
%%               -> start NumAcceptors beamhttpd_acceptor processes
%%   acceptor    -> accept/2 blocks until a client connects
%%               -> start a beamhttpd_conn under beamhttpd_conn_sup
%%               -> hand the socket over, go back to accept
%%
%% The listener must stay alive for as long as the listening socket
%% is in use: in gen_tcp the socket is closed when its owner exits.
%% @end
%%%-------------------------------------------------------------------

-module(beamhttpd_listener).

-behaviour(gen_server).

-export([
    start_link/1
]).

-export([
    init/1,
    handle_call/3,
    handle_cast/2,
    handle_info/2,
    terminate/2,
    code_change/3
]).

-define(DEFAULT_ACCEPTORS, 10).

%%--------------------------------------------------------------------
%% @doc
%% Opts is a map such as:
%%   #{port => 8080, transport => tcp, acceptors => 10}
%% @end
%%--------------------------------------------------------------------
start_link(Opts) ->
    gen_server:start_link(?MODULE, Opts, []).

init(Opts) ->
    process_flag(trap_exit, true),

    Port = maps:get(port, Opts, 8080),
    Transport = maps:get(transport, Opts, tcp),
    NumAcceptors = maps:get(acceptors, Opts, ?DEFAULT_ACCEPTORS),

    %% =================================================================
    %% >>> OPEN THE INITIAL TCP CONNECTION HERE <<<
    %%
    %% This is where the server starts listening on Port. Do it via
    %% the socket wrapper so TLS can slot in later:
    %%
    %%   {ok, ListenSocket} =
    %%       beamhttpd_socket:listen(Transport, Port, ListenOpts)
    %%
    %% which for tcp becomes:
    %%
    %%   gen_tcp:listen(Port, [binary,
    %%                         {active, false},
    %%                         {reuseaddr, true},
    %%                         {packet, http_bin},
    %%                         {backlog, 1024}])
    %%
    %% On {error, Reason} return {stop, Reason} so the supervisor
    %% sees the failure (e.g. eaddrinuse).
    %%
    %% Once listening, start the acceptor pool:
    %%
    %%   Acceptors = [beamhttpd_acceptor:start_link(ListenSocket)
    %%                || _ <- lists:seq(1, NumAcceptors)]
    %%
    %% Each acceptor then calls beamhttpd_socket:accept/2, which is
    %% where each individual client connection is accepted.
    %% =================================================================
    ListenSocket = undefined,
    Acceptors = [],

    logger:info("beamhttpd_listener: ~p port ~p (~p acceptors)",
                [Transport, Port, NumAcceptors]),

    {ok, #{
        port => Port,
        transport => Transport,
        listen_socket => ListenSocket,
        acceptors => Acceptors
    }}.

handle_call(_Request, _From, State) ->
    {reply, ok, State}.

handle_cast(_Request, State) ->
    {noreply, State}.

%% TODO: an acceptor crashed. Start a replacement so the pool stays
%% at its configured size.
handle_info({'EXIT', _Pid, _Reason}, State) ->
    {noreply, State};
handle_info(_Info, State) ->
    {noreply, State}.

%% TODO: close the listening socket with beamhttpd_socket:close/1.
terminate(_Reason, _State) ->
    ok.

code_change(_OldVsn, State, _Extra) ->
    {ok, State}.
