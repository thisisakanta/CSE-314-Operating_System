# CSE 314 Assignment Bundle

This folder keeps my work for several operating systems assignments (IPC simulation, system calls, scheduler changes, threading, and a small shell autograder). The goal is to show what each piece does and how to run or apply it with simple steps.

## What is here

- [IPC/2005047.cpp](IPC/2005047.cpp) and [IPC/poisson_random.h](IPC/poisson_random.h): C++ museum visitor simulation using pthreads, semaphores, and Poisson delays.
- [IPC/IPC Offline Specification-v.2.pdf](IPC/IPC%20Offline%20Specification-v.2.pdf): original IPC assignment brief.
- [System_Call/2005047.patch](System_Call/2005047.patch) and [System_Call/Offline-02-system-call.pdf](System_Call/Offline-02-system-call.pdf): xv6 patch that adds a few system calls plus the assignment handout.
- [Kernel-Scheduler/2005047.patch](Kernel-Scheduler/2005047.patch) and [Kernel-Scheduler/Offline3-kernel-scheduler.pdf](Kernel-Scheduler/Offline3-kernel-scheduler.pdf): xv6 scheduler patch with notes.
- [Threading/2005047.patch](Threading/2005047.patch) and [Threading/Offline_5_Threading.md](Threading/Offline_5_Threading.md): xv6 threading and sync patch plus the markdown brief.
- [Shell_Autograder/2005047.sh](Shell_Autograder/2005047.sh) and [Shell*Autograder/Offline1_Bash Scripting Assignment* Autograder Design.pdf](Shell_Autograder/Offline1_Bash%20Scripting%20Assignment_%20Autograder%20Design.pdf): bash script autograder and its instructions.

## Running the IPC simulation

- Needs a POSIX-like environment (Linux or WSL) with g++ and pthreads.
- Build: `g++ -std=c++17 -pthread IPC/2005047.cpp -o ipc_sim` (the header sits in the same folder).
- Run: `./ipc_sim <N> <M> <w> <x> <y> <z>` where `N` is regular visitors, `M` is premium visitors, and `w x y z` are step delays in seconds.
- The current code ends with an infinite `while(1);` loop after starting the threads. Add `pthread_join` calls or another exit condition if you want the program to finish.

## Applying the xv6 patches

- Start from a clean xv6-riscv tree for each task.
- Copy the matching patch file into the xv6 root.
- Apply with `git apply 2005047.patch`.
- Build and run xv6 as usual (`make qemu`). If `git apply` reports conflicts, start from a fresh xv6 checkout.

### System call patch

- File: [System_Call/2005047.patch](System_Call/2005047.patch).
- Adds sample user programs (`myprog`, `printuid`, `trace`, `load`) and kernel support for `getuid`, `trace`, and `info` style calls.
- See the handout [System_Call/Offline-02-system-call.pdf](System_Call/Offline-02-system-call.pdf) for the full problem statement.

### Kernel scheduler patch

- File: [Kernel-Scheduler/2005047.patch](Kernel-Scheduler/2005047.patch).
- Extends the xv6 scheduler with extra accounting and a mix of queue logic (ticket counts, time slices, and aging). New user helpers like `dummyproc` and `testprocinfo` are added in the Makefile.
- Read [Kernel-Scheduler/Offline3-kernel-scheduler.pdf](Kernel-Scheduler/Offline3-kernel-scheduler.pdf) for grading rules and context.

### Threading and synchronization patch

- File: [Threading/2005047.patch](Threading/2005047.patch).
- Adds `thread_create`, `thread_join`, `thread_exit`, shared page-table handling, and helper functions for user-level spinlock/mutex work in xv6. The patch also registers a test user program `threads`.
- The assignment guide is [Threading/Offline_5_Threading.md](Threading/Offline_5_Threading.md); follow it for expected behavior and testing ideas.

## Shell autograder script

- Script: [Shell_Autograder/2005047.sh](Shell_Autograder/2005047.sh). Run with bash: `bash Shell_Autograder/2005047.sh dummy <config-file>` (the script reads the second argument as the config file).
- Config file format: 11 lines in order
  1. `true|false` to allow archives
  2. Space-separated allowed archive types (zip/tar/rar)
  3. Space-separated allowed languages (c, cpp, python, sh)
  4. Total marks
  5. Penalty per mismatched output line
  6. Working directory containing submissions
  7. Start and end student ID (two numbers)
  8. Path to expected output file
  9. Penalty per violation
  10. Path to plagiarism list file
  11. Plagiarism penalty percentage (applied on total)
- The working directory is filled with folders or archives named by student ID. The script runs one source file per student, compares outputs to the expected file, moves flagged work to `issues/`, good ones to `checked/`, and writes `marks.csv` in the working directory.

## Notes

- Paths in this README are workspace relative. On Windows, prefer WSL for the xv6 and IPC parts because of pthread and semaphores.
- Keep backups of the clean xv6 tree so you can re-apply each patch without conflict.
