// cl：在指定目錄啟動 claude，不改變呼叫端 shell 的目錄。
//
//	cl            於當前目錄啟動 claude
//	cl -r [dir]   以 --resume 模式啟動
//	cl -c [dir]   以 --continue 模式啟動
package main

import (
	"fmt"
	"os"
	"os/exec"
	"path/filepath"
	"strings"
)

var version = "dev"

const usage = `用法: cl [-r | -c] [目錄]
  -r  以 --resume 模式啟動
  -c  以 --continue 模式啟動
  目錄省略時為當前目錄`

type options struct {
	claudeOpt string
	targetDir string
}

func parseArgs(args []string) (options, error) {
	var o options
	i := 0
	for ; i < len(args); i++ {
		a := args[i]
		if a == "--" {
			i++
			break
		}
		if len(a) < 2 || a[0] != '-' {
			break
		}
		switch a {
		case "-h", "--help":
			return o, errHelp
		case "-v", "--version":
			return o, errVersion
		}
		// Combined short flags like -rc behave as getopts did: the last one wins.
		for _, f := range a[1:] {
			switch f {
			case 'r':
				o.claudeOpt = "--resume"
			case 'c':
				o.claudeOpt = "--continue"
			default:
				return o, fmt.Errorf("未知選項 -%c（可用: -r, -c）", f)
			}
		}
	}
	rest := args[i:]
	if len(rest) > 1 {
		return o, fmt.Errorf("只能指定一個目錄，收到: %s", strings.Join(rest, " "))
	}
	if len(rest) == 1 {
		o.targetDir = rest[0]
	}
	return o, nil
}

var (
	errHelp    = fmt.Errorf("help")
	errVersion = fmt.Errorf("version")
)

func resolveDir(dir string) (string, error) {
	if dir == "" {
		return os.Getwd()
	}
	abs, err := filepath.Abs(dir)
	if err != nil {
		return "", err
	}
	if info, err := os.Stat(abs); err != nil || !info.IsDir() {
		return "", fmt.Errorf("找不到目錄 %s", abs)
	}
	return abs, nil
}

func main() {
	o, err := parseArgs(os.Args[1:])
	switch err {
	case nil:
	case errHelp:
		fmt.Println(usage)
		return
	case errVersion:
		fmt.Println("cl", version)
		return
	default:
		fmt.Fprintln(os.Stderr, "Error:", err)
		os.Exit(1)
	}

	dir, err := resolveDir(o.targetDir)
	if err != nil {
		fmt.Fprintln(os.Stderr, "Error:", err)
		os.Exit(1)
	}

	claude, err := exec.LookPath("claude")
	if err != nil {
		fmt.Fprintln(os.Stderr, "Error: 找不到 claude 指令")
		os.Exit(1)
	}

	var claudeArgs []string
	if o.claudeOpt != "" {
		claudeArgs = append(claudeArgs, o.claudeOpt)
	}
	os.Exit(run(claude, dir, claudeArgs))
}
