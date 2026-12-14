package main

import "testing"

func TestParseArgs(t *testing.T) {
	cases := []struct {
		args    []string
		opt     string
		dir     string
		wantErr bool
	}{
		{nil, "", "", false},
		{[]string{"-r"}, "--resume", "", false},
		{[]string{"-c", "foo"}, "--continue", "foo", false},
		{[]string{"-rc"}, "--continue", "", false},
		{[]string{"-r", "-c"}, "--continue", "", false},
		{[]string{"--", "-weird"}, "", "-weird", false},
		{[]string{"-x"}, "", "", true},
		{[]string{"a", "b"}, "", "", true},
	}
	for _, c := range cases {
		o, err := parseArgs(c.args)
		if (err != nil) != c.wantErr {
			t.Errorf("%v: err=%v", c.args, err)
			continue
		}
		if !c.wantErr && (o.claudeOpt != c.opt || o.targetDir != c.dir) {
			t.Errorf("%v: got %+v", c.args, o)
		}
	}
}
