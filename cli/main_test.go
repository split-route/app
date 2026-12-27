package main

import (
	"bufio"
	"encoding/json"
	"net"
	"os"
	"path/filepath"
	"reflect"
	"strings"
	"testing"
)

func TestRequest(t *testing.T) {
	for _, c := range []struct {
		line   string
		action string
		args   string
	}{
		{"connect", "connect", `{}`},
		{"pause 30", "pause", `{"minutes":30}`},
		{"sub add https://x.example/s Work", "add_subscription", `{"url":"https://x.example/s","name":"Work"}`},
		{"test a b", "test_servers", `{"servers":["a","b"]}`},
		{"test", "test_servers", `{}`},
		{"rule off Ads", "edit_rule", `{"on":false,"rule":"Ads"}`},
		{"rule add Bank direct bank.example 10.0.0.0/8 fe80::1 port:22 port:80-90 app:/A.app", "add_rule",
			`{"name":"Bank","action":"direct","match":{"domain_suffix":["bank.example"],"ip_cidr":["10.0.0.0/8","fe80::1"],"port":[22],"port_range":["80:90"],"applications":["/A.app"]}}`},
		{"set tun_mtu 1400", "set_settings", `{"values":{"tun_mtu":1400}}`},
		{"set theme dark", "set_settings", `{"values":{"theme":"dark"}}`},
		{`set dns_servers ["1.1.1.1"]`, "set_settings", `{"values":{"dns_servers":["1.1.1.1"]}}`},
		{"server import /a/b.ovpn Work", "add_server_file", `{"path":"/a/b.ovpn","name":"Work"}`},
		{"changes 5", "recent_changes", `{"limit":5}`},
		{"server add -", "add_servers", `{"text":"from stdin"}`},
		{`call status {"a":1}`, "status", `{"a":1}`},
	} {
		action, args, err := request(strings.Fields(c.line), strings.NewReader("from stdin"))
		if err != nil {
			t.Errorf("%s: %v", c.line, err)
			continue
		}
		b, _ := json.Marshal(args)
		var got, want any
		json.Unmarshal(b, &got)
		json.Unmarshal([]byte(c.args), &want)
		if action != c.action || !reflect.DeepEqual(got, want) {
			t.Errorf("%s: %s %s", c.line, action, b)
		}
	}
	for _, line := range []string{"nothing", "use", "pause soon", "connect now", "rule add x direct", "rule add x direct foo:bar", "set theme", "call x notjson"} {
		if _, _, err := request(strings.Fields(line), strings.NewReader("")); err == nil {
			t.Errorf("%s: no error", line)
		}
	}
}

func TestShow(t *testing.T) {
	var b strings.Builder
	show(&b, `{"result":[{"name":"a\u001b[31m\u202e","on":true,"apps":["x","y"]},{"name":"b"}],"note":"kept"}`)
	if want := "name: a[31m\non: yes\napps: x, y\n\nname: b\nkept\n"; b.String() != want {
		t.Errorf("%q", b.String())
	}
	b.Reset()
	show(&b, "Kept.")
	if b.String() != "Kept.\n" {
		t.Errorf("%q", b.String())
	}
}

// serve answers as the app does, and gives the arguments of each call.
func serve(t *testing.T) chan map[string]any {
	dir, err := os.MkdirTemp("/tmp", "sr")
	if err != nil {
		t.Fatal(err)
	}
	path := filepath.Join(dir, "s")
	l, err := net.Listen("unix", path)
	if err != nil {
		t.Fatal(err)
	}
	t.Cleanup(func() { l.Close(); os.RemoveAll(dir) })
	t.Setenv("SPLITROUTE_SOCKET", path)
	calls := make(chan map[string]any, 4)
	go func() {
		for {
			conn, err := l.Accept()
			if err != nil {
				return
			}
			go func() {
				defer conn.Close()
				for in := bufio.NewScanner(conn); in.Scan(); {
					var m struct {
						ID     *int
						Method string
						Params map[string]any
					}
					json.Unmarshal(in.Bytes(), &m)
					if m.ID == nil {
						continue
					}
					result := `{}`
					switch m.Method {
					case "tools/list":
						result = `{"tools":[{"name":"connect","description":"d","inputSchema":{"properties":{"revert_after":{}}}},{"name":"status","description":"d","inputSchema":{}}]}`
					case "tools/call":
						if m.Params["name"] == "status" && m.Params["arguments"].(map[string]any)["ask"] != nil {
							// The same number as the call it is about.
							id, _ := json.Marshal(m.ID)
							conn.Write([]byte(`{"jsonrpc":"2.0","id":` + string(id) + `,"method":"elicitation/create","params":{"message":"Really?"}}` + "\n"))
							in.Scan()
							var reply map[string]any
							json.Unmarshal(in.Bytes(), &reply)
							m.Params = reply
						}
						calls <- m.Params
						result = `{"content":[{"type":"text","text":"done"}],"isError":` + map[bool]string{true: "true", false: "false"}[m.Params["name"] == "bad"] + `}`
					}
					id, _ := json.Marshal(m.ID)
					conn.Write([]byte(`{"jsonrpc":"2.0","method":"notifications/x"}` + "\n" + `{"jsonrpc":"2.0","id":` + string(id) + `,"result":` + result + "}\n"))
				}
			}()
		}
	}()
	return calls
}

func TestRun(t *testing.T) {
	calls := serve(t)
	var out strings.Builder
	if err := run([]string{"connect"}, nil, &out, nil); err != nil || out.String() != "done\n" {
		t.Fatalf("%q %v", out.String(), err)
	}
	if got := (<-calls)["arguments"].(map[string]any)["revert_after"]; got != 0.0 {
		t.Errorf("a command's change must stay: revert_after is %v", got)
	}
	if err := run([]string{"--undo-after", "30", "connect"}, nil, &out, nil); err != nil {
		t.Fatal(err)
	}
	if got := (<-calls)["arguments"].(map[string]any)["revert_after"]; got != 30.0 {
		t.Errorf("revert_after is %v", got)
	}
	if err := run([]string{"status"}, nil, &out, nil); err != nil {
		t.Fatal(err)
	}
	if got := (<-calls)["arguments"].(map[string]any); len(got) != 0 {
		t.Errorf("an argument the action does not have: %v", got)
	}
	if err := run([]string{"call", "bad"}, nil, &out, nil); err == nil || err.Error() != "done" {
		t.Errorf("a refusal must be an error: %v", err)
	}
}

func TestBridge(t *testing.T) {
	serve(t)
	var out strings.Builder
	in := strings.NewReader(`{"jsonrpc":"2.0","id":7,"method":"ping"}` + "\n")
	if err := run([]string{"mcp"}, in, &out, nil); err != nil {
		t.Fatal(err)
	}
	if !strings.Contains(out.String(), `"id":7`) {
		t.Errorf("%q", out.String())
	}
}

func TestAsk(t *testing.T) {
	calls := serve(t)
	was := atTerminal
	t.Cleanup(func() { atTerminal = was })
	for _, c := range []struct {
		terminal bool
		typed    string
		want     string
	}{{true, "y\n", "accept"}, {true, "\n", "decline"}, {true, "", "decline"}, {false, "y\n", ""}} {
		atTerminal = func() bool { return c.terminal }
		var out, asked strings.Builder
		if err := run([]string{"call", "status", `{"ask":1}`}, strings.NewReader(c.typed), &out, &asked); err != nil {
			t.Fatal(err)
		}
		reply := <-calls
		if c.want == "" {
			if reply["error"] == nil || asked.Len() > 0 {
				t.Errorf("not at a terminal: %v %q", reply, asked.String())
			}
			continue
		}
		if got := reply["result"].(map[string]any)["action"]; got != c.want || !strings.Contains(asked.String(), "Really?") {
			t.Errorf("%q: %v %q", c.typed, got, asked.String())
		}
	}
}
