package main

import (
	"bufio"
	"fmt"
	"io"
	"net"
	"os"
	"path/filepath"
	"strings"
	"testing"
	"time"
)

// TestBridgeRestart is an update of the app in the middle of a session: the agent keeps its server and never says hello twice.
func TestBridgeRestart(t *testing.T) {
	dir, err := os.MkdirTemp("/tmp", "sr")
	if err != nil {
		t.Fatal(err)
	}
	defer os.RemoveAll(dir)
	path := filepath.Join(dir, "s")
	t.Setenv("SPLITROUTE_SOCKET", path)
	was := comeBack
	defer func() { comeBack = was }()

	type app struct {
		l    net.Listener
		conn net.Conn
		in   *bufio.Reader
	}
	listen := func() *app {
		l, err := net.Listen("unix", path)
		if err != nil {
			t.Fatal(err)
		}
		return &app{l: l}
	}
	line := func(r *bufio.Reader, want string) string {
		t.Helper()
		got := make(chan string, 1)
		go func() { s, _ := r.ReadString('\n'); got <- s }()
		select {
		case s := <-got:
			if !strings.Contains(s, want) {
				t.Fatalf("%q has no %q", s, want)
			}
			return s
		case <-time.After(5 * time.Second):
			t.Fatalf("no %q came", want)
			return ""
		}
	}
	accept := func(a *app) {
		a.conn, _ = a.l.Accept()
		a.in = bufio.NewReader(a.conn)
	}
	stop := func(a *app) { a.l.Close(); a.conn.Close() }

	first := listen()
	agentIn, say := io.Pipe()
	hear, agentOut := io.Pipe()
	heard := bufio.NewReader(hear)
	done := make(chan error, 1)
	go func() { done <- run([]string{"mcp"}, agentIn, agentOut, nil) }()
	accept(first)
	fmt.Fprintln(say, `{"jsonrpc":"2.0","id":0,"method":"initialize","params":{"clientInfo":{"name":"x"}}}`)
	line(first.in, "initialize")
	fmt.Fprintln(first.conn, `{"jsonrpc":"2.0","id":0,"result":{"v":1}}`)
	line(heard, `"v":1`)
	fmt.Fprintln(say, `{"jsonrpc":"2.0","method":"notifications/initialized"}`)
	line(first.in, "notifications/initialized")

	// The app goes with a call and a question open.
	fmt.Fprintln(say, `{"jsonrpc":"2.0","id":1,"method":"tools/call"}`)
	line(first.in, "tools/call")
	fmt.Fprintln(first.conn, `{"jsonrpc":"2.0","id":0,"method":"elicitation/create"}`)
	line(heard, `"id":"1-0"`)
	stop(first)
	line(heard, "closed or restarted")
	line(heard, "notifications/cancelled")

	// A call while it is away waits for it.
	go fmt.Fprintln(say, `{"jsonrpc":"2.0","id":2,"method":"tools/list"}`)
	time.Sleep(100 * time.Millisecond)
	second := listen()
	accept(second)
	line(second.in, `"name":"x"`)
	fmt.Fprintln(second.conn, `{"jsonrpc":"2.0","id":0,"result":{"v":2}}`)
	line(second.in, "notifications/initialized")
	line(heard, "list_changed") // not the second hello's answer
	line(second.in, "tools/list")
	fmt.Fprintln(second.conn, `{"jsonrpc":"2.0","id":2,"result":{}}`)
	line(heard, `"id":2`)

	// A late yes to the old question does not answer the new one, which has the same number in the app.
	fmt.Fprintln(second.conn, `{"jsonrpc":"2.0","id":0,"method":"elicitation/create"}`)
	line(heard, `"id":"2-0"`)
	fmt.Fprintln(say, `{"jsonrpc":"2.0","id":"1-0","result":{"action":"accept"}}`)
	fmt.Fprintln(say, `{"jsonrpc":"2.0","id":"2-0","result":{"action":"decline"}}`)
	if s := line(second.in, "decline"); !strings.Contains(s, `"id":0`) {
		t.Errorf("the app's own id is lost: %s", s)
	}

	// One that does not come back is an answer, not silence, and not the end.
	comeBack = 0
	stop(second)
	time.Sleep(50 * time.Millisecond)
	fmt.Fprintln(say, `{"jsonrpc":"2.0","id":3,"method":"tools/list"}`)
	if s := line(heard, `"id":3`); !strings.Contains(s, "error") {
		t.Errorf("%s", s)
	}
	say.Close()
	select {
	case err := <-done:
		if err != nil {
			t.Error(err)
		}
	case <-time.After(5 * time.Second):
		t.Error("it stays after the agent left")
	}
}
