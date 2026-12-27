// Command splitroute drives the Split Route app from a terminal, and lets AI agents do it over MCP (`splitroute mcp`).
//
// It holds no logic of its own: the app offers actions over a socket (lib/control), and a command here is one of them. The risky ones ask the
// person first: here at a terminal, else in the app.
package main

import (
	"bufio"
	"encoding/json"
	"errors"
	"fmt"
	"io"
	"os"
	"path/filepath"
	"sort"
	"strconv"
	"strings"
)

var version = "dev"

// command is a shortcut for an action. Its arguments fill params in order; a last one that ends in "..." takes the rest as a list.
type command struct {
	words  string
	action string
	params []string
	// needs is how many of params must be given.
	needs int
	help  string
	// fixed arguments the command always sends.
	fixed map[string]any
}

var commands = []command{
	{"status", "status", nil, 0, "The connection, server, profile and service", nil},
	{"connect", "connect", nil, 0, "Turn the VPN on and wait until it is up", nil},
	{"disconnect", "disconnect", nil, 0, "Turn it off (asks)", nil},
	{"pause", "pause", []string{"minutes"}, 0, "Turn it off for some minutes (asks)", nil},
	{"servers", "list_servers", []string{"group"}, 0, "List servers", nil},
	{"use", "use_server", []string{"server"}, 1, "Use a server (asks)", nil},
	{"auto", "use_auto", []string{"group", "mode"}, 1, "Let Auto choose in a group (asks)", nil},
	{"test", "test_servers", []string{"servers..."}, 0, "Measure the latency of servers", nil},
	{"server show", "get_server", []string{"server"}, 1, "One server with its settings", nil},
	{"server add", "add_servers", []string{"text"}, 1, "Add servers from links or a configuration (- reads stdin)", nil},
	{"server import", "add_server_file", []string{"path", "name"}, 1, "Add the servers of a file (.ovpn, .conf, .json, .yaml)", nil},
	{"server remove", "remove_servers", []string{"servers..."}, 1, "Remove servers (asks)", nil},
	{"sub list", "list_subscriptions", nil, 0, "List subscriptions", nil},
	{"sub add", "add_subscription", []string{"url", "name"}, 1, "Add a subscription", nil},
	{"sub update", "update_subscriptions", []string{"subscription"}, 0, "Download one again, or all", nil},
	{"sub remove", "remove_subscription", []string{"subscription"}, 1, "Remove a subscription and its servers (asks)", nil},
	{"rules", "list_rules", nil, 0, "List the rules of the profile in use", nil},
	{"rule show", "get_rule", []string{"rule"}, 1, "One rule with what it matches", nil},
	{"rule ready", "list_ready_rules", nil, 0, "List the ready-made rules", nil},
	{"rule add-ready", "add_rule", []string{"ready", "action"}, 2, "Add a ready-made rule", nil},
	{"rule on", "edit_rule", []string{"rule"}, 1, "Turn a rule on (asks)", map[string]any{"on": true}},
	{"rule off", "edit_rule", []string{"rule"}, 1, "Turn a rule off (asks)", map[string]any{"on": false}},
	{"rule set", "edit_rule", []string{"rule", "action", "server"}, 2, "Change where a rule sends (asks)", nil},
	{"rule move", "move_rule", []string{"rule", "position"}, 2, "Move a rule in the order (asks)", nil},
	{"rule remove", "remove_rule", []string{"rule"}, 1, "Remove a rule (asks)", nil},
	{"default", "set_default_route", []string{"action", "server"}, 1, "Where unmatched traffic goes (asks)", nil},
	{"route", "test_route", []string{"target"}, 1, "Which rule decides for a site", nil},
	{"profiles", "list_profiles", nil, 0, "List routing profiles", nil},
	{"profile", "use_profile", []string{"profile"}, 1, "Use a routing profile (asks)", nil},
	{"settings", "list_settings", nil, 0, "List every setting", nil},
	{"ip", "exit_address", nil, 0, "The address websites see", nil},
	{"speed", "test_speed", nil, 0, "Measure the speed", nil},
	{"leaks", "test_leaks", nil, 0, "Check for leaks", nil},
	{"diagnose", "diagnose", nil, 0, "Find why it does not connect", nil},
	{"traffic", "traffic", []string{"range"}, 0, "How much went through", nil},
	{"logs", "logs", []string{"lines"}, 0, "The service's log (needs Private activity)", nil},
	{"changes", "recent_changes", []string{"limit"}, 0, "What changed lately, and who did it", nil},
	{"keep", "keep_changes", nil, 0, "Keep changes that would be undone", nil},
	{"undo", "undo_changes", nil, 0, "Undo changes that wait to be kept", nil},
}

func usage(w io.Writer) {
	fmt.Fprint(w, "splitroute controls the Split Route app.\n\nUsage: splitroute [--json] [--undo-after seconds] <command> [arguments]\n\n")
	row := func(use, help string) { fmt.Fprintf(w, "  %-42s %s\n", use, help) }
	for _, c := range commands {
		use := c.words
		for i, p := range c.params {
			if i < c.needs {
				use += " <" + p + ">"
			} else {
				use += " [" + p + "]"
			}
		}
		row(use, c.help)
	}
	row("rule add <name> <action> <match>...", "Add a rule: example.com, 10.0.0.0/8, port:22, app:/Applications/X.app")
	row("set <key> <value>", "Change a setting (risky ones ask)")
	fmt.Fprintln(w)
	row("tools [name]", "Every action, or one with its arguments")
	row("call <action> [json]", "Run any action (- reads the JSON from stdin)")
	row("mcp", "Speak MCP over stdin and stdout, for AI agents")
	row("version", "")
	fmt.Fprint(w, "\nCommands marked (asks) ask here, or in the app when this is not a terminal.\nRules send traffic direct, tunnel or block. Changes stay unless --undo-after is given.\n")
}

// request turns a command line into an action and its arguments.
func request(args []string, stdin io.Reader) (string, map[string]any, error) {
	if len(args) > 1 && args[0] == "rule" && args[1] == "add" {
		return ruleAdd(args[2:])
	}
	switch args[0] {
	case "set":
		if len(args) != 3 {
			return "", nil, errors.New("usage: splitroute set <key> <value>")
		}
		return "set_settings", map[string]any{"values": map[string]any{args[1]: settingValue(args[2])}}, nil
	case "call":
		if len(args) < 2 || len(args) > 3 {
			return "", nil, errors.New("usage: splitroute call <action> [json]")
		}
		given := map[string]any{}
		if len(args) == 3 {
			text, err := textOrStdin(args[2], stdin)
			if err != nil {
				return "", nil, err
			}
			if err := json.Unmarshal([]byte(text), &given); err != nil {
				return "", nil, fmt.Errorf("the arguments are not a JSON object: %w", err)
			}
		}
		return args[1], given, nil
	}
	var best *command
	for i, c := range commands {
		words := strings.Fields(c.words)
		if len(args) >= len(words) && strings.Join(args[:len(words)], " ") == c.words && (best == nil || len(c.words) > len(best.words)) {
			best = &commands[i]
		}
	}
	if best == nil {
		return "", nil, fmt.Errorf("unknown command %q; see splitroute help", strings.Join(args, " "))
	}
	rest := args[len(strings.Fields(best.words)):]
	list := len(best.params) > 0 && strings.HasSuffix(best.params[len(best.params)-1], "...")
	if len(rest) < best.needs || (len(rest) > len(best.params) && !list) {
		return "", nil, fmt.Errorf("wrong arguments for %q; see splitroute help", best.words)
	}
	out := map[string]any{}
	for k, v := range best.fixed {
		out[k] = v
	}
	for i, p := range best.params {
		if i >= len(rest) {
			break
		}
		switch name, many := strings.CutSuffix(p, "..."); {
		case many:
			out[name] = rest[i:]
		case name == "minutes" || name == "position" || name == "lines" || name == "limit":
			n, err := strconv.Atoi(rest[i])
			if err != nil {
				return "", nil, fmt.Errorf("%s must be a number", name)
			}
			out[name] = n
		case name == "path":
			// The app has another working folder.
			path, err := filepath.Abs(rest[i])
			if err != nil {
				return "", nil, err
			}
			out[name] = path
		case name == "text":
			text, err := textOrStdin(rest[i], stdin)
			if err != nil {
				return "", nil, err
			}
			out[name] = text
		default:
			out[name] = rest[i]
		}
	}
	return best.action, out, nil
}

func textOrStdin(s string, stdin io.Reader) (string, error) {
	if s != "-" {
		return s, nil
	}
	b, err := io.ReadAll(stdin)
	return string(b), err
}

// settingValue reads what was typed as JSON (true, 1400, ["1.1.1.1"]), else as text.
func settingValue(s string) any {
	var v any
	if json.Unmarshal([]byte(s), &v) == nil && v != nil {
		return v
	}
	return s
}

// ruleAdd makes a custom rule: a bare name is a site with everything under it, a bare address or range is an address.
func ruleAdd(args []string) (string, map[string]any, error) {
	if len(args) < 3 {
		return "", nil, errors.New("usage: splitroute rule add <name> <direct|tunnel|block> <match>...")
	}
	match := map[string]any{}
	add := func(k string, v any) {
		l, _ := match[k].([]any)
		match[k] = append(l, v)
	}
	for _, m := range args[2:] {
		kind, v, ok := strings.Cut(m, ":")
		switch {
		case ok && kind == "app":
			add("applications", v)
		case ok && kind == "domain":
			add("domain", v)
		case ok && kind == "keyword":
			add("domain_keyword", v)
		case ok && kind == "process":
			add("process_name", v)
		case ok && kind == "port":
			if n, err := strconv.Atoi(v); err == nil {
				add("port", n)
			} else {
				add("port_range", strings.Replace(v, "-", ":", 1))
			}
		case isAddress(m):
			add("ip_cidr", m)
		case ok:
			return "", nil, fmt.Errorf("%q is not a match: use a site, an address, or app:, domain:, keyword:, process: or port:", m)
		default:
			add("domain_suffix", m)
		}
	}
	return "add_rule", map[string]any{"name": args[0], "action": args[1], "match": match}, nil
}

func run(args []string, stdin io.Reader, stdout, stderr io.Writer) error {
	asJSON, undoAfter := false, 0
	for len(args) > 0 && strings.HasPrefix(args[0], "--") {
		switch {
		case args[0] == "--json":
			asJSON, args = true, args[1:]
		case args[0] == "--undo-after" && len(args) > 1:
			n, err := strconv.Atoi(args[1])
			if err != nil {
				return errors.New("--undo-after needs a number of seconds")
			}
			undoAfter, args = n, args[2:]
		case args[0] == "--help":
			args = []string{"help"}
		case args[0] == "--version":
			args = []string{"version"}
		default:
			return fmt.Errorf("unknown option %s", args[0])
		}
	}
	if len(args) == 0 || args[0] == "help" || args[0] == "-h" {
		usage(stdout)
		return nil
	}
	if args[0] == "version" {
		fmt.Fprintln(stdout, version)
		return nil
	}
	if args[0] == "mcp" {
		conn, err := dial()
		if err != nil {
			return err
		}
		return runBridge(conn, stdin, stdout)
	}
	var action string
	var given map[string]any
	if args[0] != "tools" {
		var err error
		if action, given, err = request(args, stdin); err != nil {
			return err
		}
	}
	conn, err := dial()
	if err != nil {
		return err
	}
	defer conn.Close()
	var ask func(string) bool
	if atTerminal() {
		ask = func(question string) bool { return confirm(question, stdin, stderr) }
	}
	c, err := newClient(conn, ask)
	if err != nil {
		return err
	}
	tools, err := c.tools()
	if err != nil {
		return err
	}
	if args[0] == "tools" {
		return printTools(stdout, tools, args[1:])
	}
	for _, t := range tools {
		// A person at a terminal means it: only an agent has to say that it still gets through.
		if _, set := given["revert_after"]; t.Name == action && t.InputSchema.Properties["revert_after"] != nil && !set {
			given["revert_after"] = undoAfter
		}
	}
	text, err := c.call(action, given)
	if err != nil {
		return err
	}
	if asJSON {
		fmt.Fprintln(stdout, text)
		return nil
	}
	show(stdout, text)
	return nil
}

// atTerminal reports whether a person can see a question and type the answer. A script or an agent's shell can't: there the app asks.
var atTerminal = func() bool {
	null, err := os.Stat(os.DevNull)
	if err != nil {
		return false
	}
	for _, f := range []*os.File{os.Stdin, os.Stderr} {
		s, err := f.Stat()
		if err != nil || s.Mode()&os.ModeCharDevice == 0 || os.SameFile(s, null) {
			return false
		}
	}
	return true
}

// confirm asks on the terminal; anything but yes is a no.
func confirm(question string, in io.Reader, out io.Writer) bool {
	fmt.Fprintf(out, "%s\nAllow? [y/N] ", clean(question))
	line, _ := bufio.NewReader(in).ReadString('\n')
	line = strings.ToLower(strings.TrimSpace(line))
	return line == "y" || line == "yes"
}

func printTools(w io.Writer, tools []tool, names []string) error {
	for _, t := range tools {
		if len(names) == 0 {
			fmt.Fprintf(w, "%-24s %s\n", t.Name, t.Description)
		} else if t.Name == names[0] {
			fmt.Fprintf(w, "%s\n%s\n", t.Name, t.Description)
			keys := make([]string, 0, len(t.InputSchema.Properties))
			for k := range t.InputSchema.Properties {
				keys = append(keys, k)
			}
			sort.Strings(keys)
			for _, k := range keys {
				fmt.Fprintf(w, "  %s %s\n", k, t.InputSchema.Properties[k])
			}
			if len(t.InputSchema.Required) > 0 {
				fmt.Fprintf(w, "Required: %s\n", strings.Join(t.InputSchema.Required, ", "))
			}
			return nil
		}
	}
	if len(names) > 0 {
		return fmt.Errorf("there is no action %q", names[0])
	}
	return nil
}

func main() {
	if err := run(os.Args[1:], os.Stdin, os.Stdout, os.Stderr); err != nil {
		fmt.Fprintln(os.Stderr, "splitroute:", err)
		os.Exit(1)
	}
}
