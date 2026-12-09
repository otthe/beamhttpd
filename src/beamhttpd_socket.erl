%%%-------------------------------------------------------------------
%% @doc
%% Thin wrapper around gen_tcp / ssl.
%%
%% Every other module talks to sockets only through this module, so
%% TLS can be added later without touching connection code.
%%
%% A socket is represented as {Transport, RawSocket} where Transport
%% is the atom tcp or ssl.
%%
%% TODO: implement each function by dispatching on Transport:
%%   tcp -> gen_tcp / inet
%%   ssl -> ssl
%% @end
%%%-------------------------------------------------------------------

-module(beamhttpd_socket).

-export([
    listen/3,
    accept/2,
    recv/3,
    send/2,
    setopts/2,
    controlling_process/2,
    peername/1,
    close/1
]).

-export_type([socket/0, transport/0]).

-type transport() :: tcp | ssl.
-type socket() :: {transport(), term()}.

%%--------------------------------------------------------------------
%% @doc Open a listening socket on Port.
%%
%% TODO (tcp): gen_tcp:listen(Port, Opts) with options such as
%%   [binary, {active, false}, {reuseaddr, true},
%%    {packet, http_bin}, {backlog, 1024}]
%% @end
%%--------------------------------------------------------------------
-spec listen(transport(), inet:port_number(), list()) ->
    {ok, socket()} | {error, term()}.
listen(_Transport, _Port, _Opts) ->
    {error, not_implemented}.

%%--------------------------------------------------------------------
%% @doc Block until a client connects to ListenSocket.
%% TODO (tcp): gen_tcp:accept(Raw, Timeout)
%% @end
%%--------------------------------------------------------------------
-spec accept(socket(), timeout()) -> {ok, socket()} | {error, term()}.
accept(_ListenSocket, _Timeout) ->
    {error, not_implemented}.

-spec recv(socket(), non_neg_integer(), timeout()) ->
    {ok, term()} | {error, term()}.
recv(_Socket, _Length, _Timeout) ->
    {error, not_implemented}.

-spec send(socket(), iodata()) -> ok | {error, term()}.
send(_Socket, _Data) ->
    {error, not_implemented}.

-spec setopts(socket(), list()) -> ok | {error, term()}.
setopts(_Socket, _Opts) ->
    {error, not_implemented}.

%% Hand ownership of the socket to the connection process after accept.
-spec controlling_process(socket(), pid()) -> ok | {error, term()}.
controlling_process(_Socket, _Pid) ->
    {error, not_implemented}.

-spec peername(socket()) ->
    {ok, {inet:ip_address(), inet:port_number()}} | {error, term()}.
peername(_Socket) ->
    {error, not_implemented}.

-spec close(socket()) -> ok.
close(_Socket) ->
    ok.
