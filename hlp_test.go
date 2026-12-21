package main

import "testing"

func TestGUIURL(t *testing.T) {
	for _, c := range []struct {
		addr string
		tls  bool
		want string
	}{
		{"127.0.0.1:8384", false, "http://127.0.0.1:8384"},
		{"0.0.0.0:8384", true, "https://127.0.0.1:8384"},
		{":8384", false, "http://127.0.0.1:8384"},
		{"[::]:8384", false, "http://[::1]:8384"},
		{"/run/st.sock", false, "unix:///run/st.sock"},
		{"/run/st.sock", true, "unixs:///run/st.sock"},
	} {
		if got := guiURL(c.addr, c.tls); got != c.want {
			t.Errorf("guiURL(%q, %v) = %q, want %q", c.addr, c.tls, got, c.want)
		}
	}
}

func TestSTGUIAddress(t *testing.T) {
	for _, c := range []struct{ in, want string }{
		{"127.0.0.1:8384", "http://127.0.0.1:8384"},
		{"0.0.0.0:8384", "http://127.0.0.1:8384"},
		{"https://0.0.0.0:8384/", "https://127.0.0.1:8384"},
		{"http://host:8384", "http://host:8384"},
		{"unix:///run/st.sock", "unix:///run/st.sock"},
		{"unixs:///run/st.sock", "unixs:///run/st.sock"},
	} {
		if got := stGUIAddress(c.in); got != c.want {
			t.Errorf("stGUIAddress(%q) = %q, want %q", c.in, got, c.want)
		}
	}
}
