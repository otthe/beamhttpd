%%%-------------------------------------------------------------------
%% @doc
%% Acceptor process. Several of these share one listening socket and
%% block in accept/2 concurrently; the OS hands each new client to one
%% of them.
%%
%% Plain linked process (not a gen_server): it spends its whole life
%% blocked in accept, so it could not answer system messages anyway.
%% It is linked to beamhttpd_listener, which restarts it on crash.
%% @end
%%%-------------------------------------------------------------------

-module(beamhttpd_acceptor).

-export([
    start_link/1
]).

%% internal
-export([
    loop/1
]).

-define(ACCEPT_TIMEOUT, infinity).

start_link(ListenSocket) ->
    Pid = spawn_link(?MODULE, loop, [ListenSocket]),
    {ok, Pid}.

loop(ListenSocket) ->
    %% =================================================================
    %% Accept one client connection here:
    %%
    %%   case beamhttpd_socket:accept(ListenSocket, ?ACCEPT_TIMEOUT) of
    %%       {ok, Socket} ->
    %%           {ok, Pid} = beamhttpd_conn_sup:start_conn(Socket),
    %%           ok = beamhttpd_socket:controlling_process(Socket, Pid),
    %%           beamhttpd_conn:socket_ready(Pid),
    %%           loop(ListenSocket);
    %%       {error, closed} ->
    %%           exit(normal);
    %%       {error, Reason} ->
    %%           %% e.g. emfile: log, back off briefly, keep going
    %%           loop(ListenSocket)
    %%   end.
    %%
    %% The connection process must not read from the socket until
    %% controlling_process/2 has been called, hence socket_ready/1.
    %% =================================================================
    _ = ListenSocket,
    _ = ?ACCEPT_TIMEOUT,
    ok.
