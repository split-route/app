package main

import (
	"bufio"
	"encoding/json"
	"errors"
	"fmt"
	"net"
	"os"
	"os/exec"
	"path/filepath"
	"strings"
	"time"
)

const bundleID = "io.splitroute.app"

// clientName is how the app knows the command line (lib/control/server.dart).
const clientName = "splitroute-cli"

// socketPath is where the app listens. SPLITROUTE_SOCKET names another place, for tests.
func socketPath() (string, error) {
	if p := os.Getenv("SPLITROUTE_SOCKET"); p != "" {
		return p, nil
	}
	home, err := os.UserHomeDir()
	if err != nil {
		return "", err
	}
	return filepath.Join(home, "Library", "Application Support", bundleID, "control", "mcp.sock"), nil
}

var errOff = errors.New("Split Route does not let other programs control it.\nTurn it on in the app: More > Agents and command line > MCP server")

// controlOff reports whether the app's switch is off.
func controlOff() bool {
	if os.Getenv("SPLITROUTE_SOCKET") != "" {
		return false
	}
	out, _ := exec.Command("/usr/bin/defaults", "read", bundleID, "flutter.control").Output()
	return strings.TrimSpace(string(out)) != "1"
}

// dial connects to the app, and starts it with its window closed when it does not run.
func dial() (net.Conn, error) {
	path, err := socketPath()
	if err != nil {
		return nil, err
	}
	conn, err := net.Dial("unix", path)
	if err == nil || os.Getenv("SPLITROUTE_SOCKET") != "" {
		return conn, err
	}
	// Asked first: the app would start and never answer.
	if controlOff() {
		return nil, errOff
	}
	// The app this program is in, when it is in one; else the installed one.
	args := []string{"-gj", "-b", bundleID, "--args", "--hidden"}
	if exe, err := os.Executable(); err == nil {
		if exe, err = filepath.EvalSymlinks(exe); err == nil {
			if app, _, ok := strings.Cut(exe, ".app/Contents/"); ok {
				args = []string{"-gj", app + ".app", "--args", "--hidden"}
			}
		}
	}
	if out, err := exec.Command("/usr/bin/open", args...).CombinedOutput(); err != nil {
		return nil, fmt.Errorf("Split Route could not be started: %s", strings.TrimSpace(string(out)))
	}
	for deadline := time.Now().Add(15 * time.Second); time.Now().Before(deadline); time.Sleep(200 * time.Millisecond) {
		if conn, err = net.Dial("unix", path); err == nil {
			return conn, nil
		}
	}
	return nil, fmt.Errorf("Split Route started but does not answer: %w", err)
}

type client struct {
	conn net.Conn
	in   *bufio.Reader
	id   int
	// ask shows the app's question and gives the answer. Nil when nobody is at a terminal: the app then asks in its window.
	ask func(question string) bool
}

type tool struct {
	Name        string `json:"name"`
	Description string `json:"description"`
	InputSchema struct {
		Properties map[string]json.RawMessage `json:"properties"`
		Required   []string                   `json:"required"`
	} `json:"inputSchema"`
}

func newClient(conn net.Conn, ask func(string) bool) (*client, error) {
	c := &client{conn: conn, in: bufio.NewReader(conn), ask: ask}
	can := map[string]any{}
	if ask != nil {
		can["elicitation"] = map[string]any{"form": map[string]any{}}
	}
	params := map[string]any{
		"protocolVersion": "2025-06-18",
		"capabilities":    can,
		"clientInfo":      map[string]any{"name": clientName, "version": version},
	}
	if err := c.request("initialize", params, nil); err != nil {
		return nil, err
	}
	return c, c.send(map[string]any{"jsonrpc": "2.0", "method": "notifications/initialized"})
}

func (c *client) send(m any) error {
	b, err := json.Marshal(m)
	if err != nil {
		return err
	}
	_, err = c.conn.Write(append(b, '\n'))
	return err
}

func (c *client) request(method string, params, result any) error {
	c.id++
	if err := c.send(map[string]any{"jsonrpc": "2.0", "id": c.id, "method": method, "params": params}); err != nil {
		return err
	}
	for {
		line, err := c.in.ReadBytes('\n')
		if err != nil {
			return errors.New("Split Route closed the connection")
		}
		var m struct {
			ID     *int   `json:"id"`
			Method string `json:"method"`
			Params struct {
				Message string `json:"message"`
			} `json:"params"`
			Result json.RawMessage `json:"result"`
			Error  *struct {
				Message string `json:"message"`
			} `json:"error"`
		}
		if err := json.Unmarshal(line, &m); err != nil {
			return err
		}
		// The app's own requests have numbers of their own, which can be the same as one of ours.
		if m.Method != "" {
			if err := c.answer(m.ID, m.Method, m.Params.Message); err != nil {
				return err
			}
			continue
		}
		if m.ID == nil || *m.ID != c.id {
			continue
		}
		if m.Error != nil {
			return errors.New(m.Error.Message)
		}
		if result == nil {
			return nil
		}
		return json.Unmarshal(m.Result, result)
	}
}

// answer replies to a request of the app. A notification has no id and needs none.
func (c *client) answer(id *int, method, question string) error {
	if id == nil {
		return nil
	}
	reply := map[string]any{"jsonrpc": "2.0", "id": *id}
	switch {
	case method == "elicitation/create" && c.ask != nil:
		action := "decline"
		if c.ask(question) {
			action = "accept"
		}
		r := map[string]any{"action": action}
		if action == "accept" {
			r["content"] = map[string]any{}
		}
		reply["result"] = r
	case method == "ping":
		reply["result"] = map[string]any{}
	default:
		reply["error"] = map[string]any{"code": -32601, "message": "not supported"}
	}
	return c.send(reply)
}

func (c *client) tools() ([]tool, error) {
	var r struct {
		Tools []tool `json:"tools"`
	}
	err := c.request("tools/list", map[string]any{}, &r)
	return r.Tools, err
}

// call runs an action and gives its answer: a text, or JSON. An action the app refused is an error with its reason.
func (c *client) call(name string, args map[string]any) (string, error) {
	var r struct {
		IsError bool `json:"isError"`
		Content []struct {
			Text string `json:"text"`
		} `json:"content"`
	}
	if err := c.request("tools/call", map[string]any{"name": name, "arguments": args}, &r); err != nil {
		return "", err
	}
	var parts []string
	for _, p := range r.Content {
		parts = append(parts, p.Text)
	}
	text := strings.Join(parts, "\n")
	if r.IsError {
		return "", errors.New(text)
	}
	return text, nil
}
