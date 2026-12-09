%%%-------------------------------------------------------------------
%% @doc
%% One process per client connection (see architecture1.png,
%% "Connection layer").
%%
%% States:
%%   wait_for_socket  until the acceptor has handed over ownership
%%   read_request     request line + headers ({packet, http_bin})
%%   read_body        Content-Length or chunked body
%%   respond          route, build and send the response, then either
%%                    loop back to read_request (keep-alive) or stop
%% @end
%%%-------------------------------------------------------------------

-module(beamhttpd_conn).

-behaviour(gen_statem).

-export([
    start_link/1,
    socket_ready/1
]).

-export([
    init/1,
    callback_mode/0,
    terminate/3,
    code_change/4
]).

%% states
-export([
    wait_for_socket/3,
    read_request/3,
    read_body/3,
    respond/3
]).

-define(IDLE_TIMEOUT, 60000).
-define(MAX_HEADERS, 100).

-record(data, {
    socket :: beamhttpd_socket:socket(),
    method :: undefined | atom() | binary(),
    path :: undefined | binary(),
    version :: undefined | {non_neg_integer(), non_neg_integer()},
    headers = [] :: [{binary(), binary()}],
    body = <<>> :: binary(),
    keep_alive = true :: boolean()
}).

%%%===================================================================
%%% API
%%%===================================================================

start_link(Socket) ->
    gen_statem:start_link(?MODULE, Socket, []).

%% Called by the acceptor after controlling_process/2.
socket_ready(Pid) ->
    gen_statem:cast(Pid, socket_ready).

%%%===================================================================
%%% gen_statem callbacks
%%%===================================================================

callback_mode() ->
    [state_functions, state_enter].

init(Socket) ->
    {ok, wait_for_socket, #data{socket = Socket}}.

terminate(_Reason, _State, _Data) ->
    %% TODO: beamhttpd_socket:close(Data#data.socket)
    ok.

code_change(_OldVsn, State, Data, _Extra) ->
    {ok, State, Data}.

%%%===================================================================
%%% States
%%%===================================================================

wait_for_socket(enter, _OldState, _Data) ->
    keep_state_and_data;
wait_for_socket(cast, socket_ready, Data) ->
    {next_state, read_request, Data};
wait_for_socket(_EventType, _Event, _Data) ->
    keep_state_and_data.

%% TODO: read the request line, then headers, until http_eoh.
%% Hint: beamhttpd_socket:setopts(Socket, [{active, once}]) and
%% handle {http, Sock, {http_request, Method, Uri, Version}},
%% {http, Sock, {http_header, ...}} and {http, Sock, http_eoh} here
%% as info events. Use ?IDLE_TIMEOUT as a state timeout and
%% ?MAX_HEADERS as a limit.
read_request(enter, _OldState, _Data) ->
    keep_state_and_data;
read_request(info, _Msg, _Data) ->
    keep_state_and_data;
read_request(_EventType, _Event, _Data) ->
    keep_state_and_data.

%% TODO: switch socket to {packet, raw} and read the body according
%% to Content-Length or Transfer-Encoding: chunked.
read_body(enter, _OldState, _Data) ->
    keep_state_and_data;
read_body(_EventType, _Event, _Data) ->
    keep_state_and_data.

%% TODO: hand the request to the router/handlers, send the response,
%% then reset per-request fields and go back to read_request if
%% keep_alive, else {stop, normal}.
%% A hardcoded "200 OK / Hello" is a good first milestone.
respond(enter, _OldState, _Data) ->
    keep_state_and_data;
respond(_EventType, _Event, _Data) ->
    keep_state_and_data.
