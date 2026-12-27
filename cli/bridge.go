package main

import (
	"bufio"
	"encoding/json"
	"errors"
	"fmt"
	"io"
	"net"
	"strconv"
	"strings"
	"time"
)

// comeBack is how long the app has to come back by itself after it went away. It quits for an update, and starting it meanwhile would
// start the old one, or one that is half replaced.
var comeBack = 30 * time.Second

// message is a JSON-RPC message with its fields as they came.
type message map[string]json.RawMessage

func (m message) id() string { return string(m["id"]) }

func (m message) method() string {
	var s string
	json.Unmarshal(m["method"], &s)
	return s
}

// bridge is `splitroute mcp`: an agent's MCP client speaks over stdin and stdout, the app over its socket. It outlives the app: agents
// start this once and don't start it again, so when the app restarts (an update) it connects and says hello again for them.
type bridge struct {
	out  io.Writer
	conn net.Conn
	// lines come from the connection with this number; what an older one still had to say is dropped.
	number int
	lines  chan fromApp
	gone   time.Time

	// The agent's hello, said again to an app that restarted.
	hello, ready message
	// The agent's requests that wait for an answer, by id.
	waiting map[string]bool
	// The app's questions that wait for the agent's answer: the id the agent knows, and the app's own. The agent's has the connection's
	// number in it, so a late yes to a question of before the restart can't answer a new one.
	asked map[string]json.RawMessage
}

type fromApp struct {
	number int
	line   []byte
	end    bool
}

func runBridge(conn net.Conn, in io.Reader, out io.Writer) error {
	b := &bridge{out: out, lines: make(chan fromApp), waiting: map[string]bool{}, asked: map[string]json.RawMessage{}}
	b.use(conn)
	fromAgent := make(chan []byte)
	go func() {
		defer close(fromAgent)
		for r := bufio.NewReader(in); ; {
			line, err := r.ReadBytes('\n')
			if len(strings.TrimSpace(string(line))) > 0 {
				fromAgent <- line
			}
			if err != nil {
				return
			}
		}
	}()
	look := time.NewTicker(250 * time.Millisecond)
	defer look.Stop()
	for {
		select {
		case line, ok := <-fromAgent:
			if !ok {
				return b.finish()
			}
			if err := b.agentSaid(line); err != nil {
				return err
			}
		case l := <-b.lines:
			if err := b.appSaid(l); err != nil {
				return err
			}
		case <-look.C:
			if b.conn == nil {
				b.reconnect()
			}
		}
	}
}

func (b *bridge) use(conn net.Conn) {
	b.number++
	b.conn = conn
	go func(number int) {
		for r := bufio.NewReader(conn); ; {
			line, err := r.ReadBytes('\n')
			if err != nil {
				b.lines <- fromApp{number: number, end: true}
				return
			}
			b.lines <- fromApp{number: number, line: line}
		}
	}(b.number)
}

// finish is when the agent left: the app ends its side once it has seen that.
func (b *bridge) finish() error {
	if b.conn == nil {
		return nil
	}
	if c, ok := b.conn.(*net.UnixConn); ok {
		c.CloseWrite()
	}
	for limit := time.After(5 * time.Second); ; {
		select {
		case l := <-b.lines:
			if l.end && l.number == b.number {
				return nil
			}
			if !l.end {
				if err := b.appSaid(l); err != nil {
					return err
				}
			}
		case <-limit:
			return nil
		}
	}
}

func writeMessage(w io.Writer, m message) error {
	line, err := json.Marshal(m)
	if err != nil {
		return err
	}
	_, err = w.Write(append(line, '\n'))
	return err
}

func (b *bridge) agentSaid(line []byte) error {
	var m message
	if err := json.Unmarshal(line, &m); err != nil {
		return writeMessage(b.out, failure("null", -32700, "not a JSON-RPC message"))
	}
	switch {
	case m.method() == "":
		id, ok := b.asked[m.id()]
		if !ok {
			return nil // an answer to a question that is gone
		}
		delete(b.asked, m.id())
		m["id"] = id
	case m.method() == "initialize":
		b.hello = m
	case m.method() == "notifications/initialized":
		b.ready = m
	}
	if b.conn == nil {
		if m["id"] == nil {
			return nil // nobody to tell; the hello is said again anyway
		}
		if err := b.wake(); err != nil {
			return writeMessage(b.out, failure(m.id(), -32000, err.Error()))
		}
	}
	if m.method() != "" && m["id"] != nil {
		b.waiting[m.id()] = true
	}
	// A connection that just broke says so itself, and what waits is answered then.
	writeMessage(b.conn, m)
	return nil
}

func (b *bridge) appSaid(l fromApp) error {
	if l.number != b.number {
		return nil
	}
	if l.end {
		return b.lost()
	}
	var m message
	if json.Unmarshal(l.line, &m) != nil {
		return nil
	}
	if m.method() == "" {
		delete(b.waiting, m.id())
	} else if m["id"] != nil {
		id := strconv.Quote(fmt.Sprintf("%d-%s", b.number, strings.Trim(m.id(), `"`)))
		b.asked[id] = m["id"]
		m["id"] = json.RawMessage(id)
	}
	return writeMessage(b.out, m)
}

// lost is when the app went away: what waited gets an answer, as none will come.
func (b *bridge) lost() error {
	b.conn.Close()
	b.conn = nil
	b.gone = time.Now()
	for id := range b.waiting {
		if err := writeMessage(b.out, failure(id, -32000, "Split Route closed or restarted before it answered. The change may have been made: call status and look.")); err != nil {
			return err
		}
	}
	clear(b.waiting)
	for id := range b.asked {
		if err := writeMessage(b.out, message{"jsonrpc": json.RawMessage(`"2.0"`), "method": json.RawMessage(`"notifications/cancelled"`), "params": json.RawMessage(`{"requestId":` + id + `,"reason":"Split Route closed"}`)}); err != nil {
			return err
		}
	}
	clear(b.asked)
	return nil
}

// wake has the app there again for a request: it waits for one that restarts, then starts it.
func (b *bridge) wake() error {
	for {
		if b.reconnect() {
			return nil
		}
		if controlOff() {
			return errOff
		}
		if time.Since(b.gone) > comeBack {
			break
		}
		time.Sleep(200 * time.Millisecond)
	}
	conn, err := dial()
	if err != nil {
		return err
	}
	return b.greet(conn)
}

// reconnect takes the app's socket when it is there.
func (b *bridge) reconnect() bool {
	path, err := socketPath()
	if err != nil {
		return false
	}
	conn, err := net.Dial("unix", path)
	return err == nil && b.greet(conn) == nil
}

// greet says the agent's hello to a new connection. The agent had its answer already, so this one is kept from it; it is told that the
// tools may have changed, as the app may be a new version.
func (b *bridge) greet(conn net.Conn) error {
	if b.hello != nil {
		conn.SetDeadline(time.Now().Add(10 * time.Second))
		if err := writeMessage(conn, b.hello); err != nil {
			conn.Close()
			return err
		}
		// Byte by byte up to the end of the line: what follows is for the reader that use starts.
		var line []byte
		for c := make([]byte, 1); ; {
			if _, err := conn.Read(c); err != nil {
				conn.Close()
				return errors.New("Split Route closed the connection")
			}
			if c[0] == '\n' {
				break
			}
			line = append(line, c[0])
		}
		var m message
		if json.Unmarshal(line, &m) != nil || m["result"] == nil {
			conn.Close()
			return errors.New("Split Route did not accept the connection")
		}
		if b.ready != nil {
			if err := writeMessage(conn, b.ready); err != nil {
				conn.Close()
				return err
			}
		}
		conn.SetDeadline(time.Time{})
	}
	b.use(conn)
	if b.ready != nil {
		return writeMessage(b.out, message{"jsonrpc": json.RawMessage(`"2.0"`), "method": json.RawMessage(`"notifications/tools/list_changed"`)})
	}
	return nil
}

func failure(id string, code int, why string) message {
	e, _ := json.Marshal(map[string]any{"code": code, "message": why})
	return message{"jsonrpc": json.RawMessage(`"2.0"`), "id": json.RawMessage(id), "error": e}
}
