//go:build windows

package main

import (
	"errors"
	"fmt"
	"os"
	"os/exec"
	"os/signal"
)

// run starts claude as a child (Windows has no exec) and mirrors its exit code.
func run(claude, dir string, args []string) int {
	cmd := exec.Command(claude, args...)
	cmd.Dir = dir
	cmd.Stdin, cmd.Stdout, cmd.Stderr = os.Stdin, os.Stdout, os.Stderr
	// Ctrl+C reaches every process on the console; let claude handle it and keep waiting.
	signal.Ignore(os.Interrupt)
	if err := cmd.Run(); err != nil {
		var exitErr *exec.ExitError
		if errors.As(err, &exitErr) {
			return exitErr.ExitCode()
		}
		fmt.Fprintln(os.Stderr, "Error: 無法啟動 claude:", err)
		return 1
	}
	return 0
}
