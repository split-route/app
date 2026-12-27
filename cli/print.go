package main

import (
	"bytes"
	"encoding/json"
	"fmt"
	"io"
	"net/netip"
	"strings"
	"unicode"
)

func isAddress(s string) bool {
	if _, err := netip.ParsePrefix(s); err == nil {
		return true
	}
	_, err := netip.ParseAddr(s)
	return err == nil
}

// field is one key of an answer; a slice of them keeps the order the app gave.
type field struct {
	key   string
	value any
}

// decode reads JSON with the keys of an object in their order, which a map would lose.
func decode(d *json.Decoder) (any, error) {
	t, err := d.Token()
	if err != nil {
		return nil, err
	}
	switch t {
	case json.Delim('{'):
		out := []field{}
		for d.More() {
			k, err := d.Token()
			if err != nil {
				return nil, err
			}
			v, err := decode(d)
			if err != nil {
				return nil, err
			}
			out = append(out, field{k.(string), v})
		}
		_, err = d.Token()
		return out, err
	case json.Delim('['):
		out := []any{}
		for d.More() {
			v, err := decode(d)
			if err != nil {
				return nil, err
			}
			out = append(out, v)
		}
		_, err = d.Token()
		return out, err
	}
	return t, nil
}

// show writes an answer for a person: a text as it is, an object as "key: value" lines, a list with a blank line between its objects.
func show(w io.Writer, text string) {
	d := json.NewDecoder(bytes.NewBufferString(text))
	d.UseNumber()
	v, err := decode(d)
	if err != nil || d.More() {
		fmt.Fprintln(w, clean(text))
		return
	}
	if o, ok := v.([]field); ok && len(o) > 0 && o[0].key == "result" {
		// What a change gives, then what is to be known about it.
		write(w, o[0].value, "")
		for _, f := range o[1:] {
			fmt.Fprintln(w, scalar(f.value))
		}
		return
	}
	write(w, v, "")
}

func write(w io.Writer, v any, indent string) {
	switch v := v.(type) {
	case []field:
		for _, f := range v {
			switch f.value.(type) {
			case []field, []any:
				if flat, ok := inline(f.value); ok {
					fmt.Fprintf(w, "%s%s: %s\n", indent, f.key, flat)
					continue
				}
				fmt.Fprintf(w, "%s%s:\n", indent, f.key)
				write(w, f.value, indent+"  ")
			default:
				fmt.Fprintf(w, "%s%s: %s\n", indent, f.key, scalar(f.value))
			}
		}
	case []any:
		for i, x := range v {
			if _, ok := x.([]field); ok {
				if i > 0 {
					fmt.Fprintln(w)
				}
				write(w, x, indent)
			} else {
				fmt.Fprintf(w, "%s%s\n", indent, scalar(x))
			}
		}
	default:
		fmt.Fprintf(w, "%s%s\n", indent, scalar(v))
	}
}

// inline is a list of plain values on one line.
func inline(v any) (string, bool) {
	l, ok := v.([]any)
	if !ok {
		return "", false
	}
	parts := make([]string, 0, len(l))
	for _, x := range l {
		switch x.(type) {
		case []field, []any:
			return "", false
		}
		parts = append(parts, scalar(x))
	}
	return strings.Join(parts, ", "), true
}

func scalar(v any) string {
	switch v := v.(type) {
	case nil:
		return "-"
	case bool:
		if v {
			return "yes"
		}
		return "no"
	case []field, []any:
		var b strings.Builder
		write(&b, v, "")
		return strings.TrimSpace(b.String())
	}
	return clean(fmt.Sprint(v))
}

// clean drops control characters: a server's name comes from its provider, and must not write escape codes to the terminal.
func clean(s string) string {
	return strings.Map(func(r rune) rune {
		if r != '\n' && r != '\t' && (unicode.IsControl(r) || unicode.Is(unicode.Bidi_Control, r)) {
			return -1
		}
		return r
	}, s)
}
