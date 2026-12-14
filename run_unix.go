//go:build !windows

package main

import (
	"fmt"
	"os"
	"syscall"
)

// run replaces this process with claude, so signals and the terminal go straight to it.
func run(claude, dir string, args []string) int {
	if err := os.Chdir(dir); err != nil {
		fmt.Fprintln(os.Stderr, "Error:", err)
		return 1
	}
	argv := append([]string{"claude"}, args...)
	err := syscall.Exec(claude, argv, os.Environ())
	fmt.Fprintln(os.Stderr, "Error: 無法啟動 claude:", err)
	return 1
}
