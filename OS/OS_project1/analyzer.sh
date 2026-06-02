
#!/bin/bash

# System Call Analyzer - Using strace as per course requirement
# Course: Operating Systems and System Programming

# List of system calls we must analyze
REQUIRED_SYSCALLS="open,openat,read,write,close,execve,fork,clone,mmap,access,stat,fstat,lseek,exit,exit_group"

# Color codes for better readability (optional)
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

# -------------------------------------------------------------------
# Function: print description and purpose for a given syscall
# -------------------------------------------------------------------
describe_syscall() {
    local syscall="$1"
    case "$syscall" in
        open)
            echo "  Description: Opens a file and returns a file descriptor."
            echo "  Purpose:    Used to access files by pathname."
            ;;
        openat)
            echo "  Description: Opens a file relative to a directory file descriptor."
            echo "  Purpose:    Same as open but with directory fd for relative paths."
            ;;
        read)
            echo "  Description: Reads data from a file descriptor into a buffer."
            echo "  Purpose:    Retrieves bytes from a file, pipe, or socket."
            ;;
        write)
            echo "  Description: Writes data from a buffer to a file descriptor."
            echo "  Purpose:    Outputs bytes to a file, pipe, or terminal."
            ;;
        close)
            echo "  Description: Closes a file descriptor."
            echo "  Purpose:    Releases the resource associated with the descriptor."
            ;;
        execve)
            echo "  Description: Executes a new program, replacing the current process."
            echo "  Purpose:    Transforms the calling process into a new program."
            ;;
        fork)
            echo "  Description: Creates a child process by duplicating the parent."
            echo "  Purpose:    Used to spawn a new process (obsolete, but still works)."
            ;;
        clone)
            echo "  Description: Creates a new process (used for threads)."
            echo "  Purpose:    More flexible than fork, allows sharing of resources."
            ;;
        mmap)
            echo "  Description: Maps files or devices into memory."
            echo "  Purpose:    Efficient file I/O and memory allocation."
            ;;
        access)
            echo "  Description: Checks real user's permissions for a file."
            echo "  Purpose:    Tests if the calling process can access a file."
            ;;
        stat)
            echo "  Description: Gets file status (metadata) by pathname."
            echo "  Purpose:    Retrieves size, permissions, timestamps, etc."
            ;;
        fstat)
            echo "  Description: Gets file status (metadata) by file descriptor."
            echo "  Purpose:    Same as stat but for an already open file."
            ;;
        lseek)
            echo "  Description: Repositions the read/write file offset."
            echo "  Purpose:    Moves the pointer inside a file for next read/write."
            ;;
        exit)
            echo "  Description: Terminates the calling process."
            echo "  Purpose:    Ends the process with a status code."
            ;;
        exit_group)
            echo "  Description: Terminates all threads in the process."
            echo "  Purpose:    Used by glibc to exit the entire program."
            ;;
        *)
            echo "  Description: (no specific description available)"
            echo "  Purpose:    System call used by the command."
            ;;
    esac
}

# -------------------------------------------------------------------
# Function: interpret return value (e.g., -1 ENOENT -> explanation)
# -------------------------------------------------------------------
interpret_return() {
    local ret="$1"
    if [[ "$ret" =~ ^[0-9]+$ ]] && [ "$ret" -ge 0 ]; then
        echo "  Return value: $ret (success)"
    elif [[ "$ret" =~ ^-1\ +(.*) ]]; then
        local err_msg="${BASH_REMATCH[1]}"
        case "$err_msg" in
            ENOENT)  echo "  Return value: -1 (ENOENT: No such file or directory)" ;;
            EACCES)  echo "  Return value: -1 (EACCES: Permission denied)" ;;
            EBADF)   echo "  Return value: -1 (EBADF: Bad file descriptor)" ;;
            EINVAL)  echo "  Return value: -1 (EINVAL: Invalid argument)" ;;
            ENOMEM)  echo "  Return value: -1 (ENOMEM: Out of memory)" ;;
            *)       echo "  Return value: -1 ($err_msg)" ;;
        esac
    else
        echo "  Return value: $ret"
    fi
}

# -------------------------------------------------------------------
# Main interactive shell
# -------------------------------------------------------------------
echo -e "${GREEN}════════════════════════════════════════════════════════${NC}"
echo -e "${GREEN}        System Call Analyzer (using strace)${NC}"
echo -e "${GREEN}════════════════════════════════════════════════════════${NC}"
echo "Type any shell command (e.g., ls, cat /etc/hostname)"
echo "Type 'exit' to quit."
echo

while true; do
    echo -ne "${YELLOW}mysh> ${NC}"
    read -r user_cmd

    if [[ "$user_cmd" == "exit" ]]; then
        echo "Exiting analyzer."
        break
    fi

    if [[ -z "$user_cmd" ]]; then
        continue
    fi

    echo -e "\n${CYAN}─── Analysis for: $user_cmd ───${NC}\n"

    # Run strace: trace only required syscalls, decode file descriptors, show all args.
    # Use a temporary file to capture output.
    tmpfile=$(mktemp)
    strace -e trace="$REQUIRED_SYSCALLS" -v -f -q --decode-fds=all \
           sh -c "$user_cmd" 2> "$tmpfile"

    # Parse the strace output line by line
    while IFS= read -r line; do
        # Extract syscall name: look for word before '('
        if [[ "$line" =~ ^([a-zA-Z0-9_]+)\( ]]; then
            syscall_name="${BASH_REMATCH[1]}"
        else
            continue
        fi

        # We only care about our required list (already filtered by strace)
        echo -e "${GREEN}System call: $syscall_name${NC}"
        describe_syscall "$syscall_name"

        # Extract the parameter part (between '(' and ')')
        if [[ "$line" =~ ^[a-zA-Z0-9_]+\\((.*)\\)[[:space:]]*=[[:space:]]*(.*)$ ]]; then
            params="${BASH_REMATCH[1]}"
            retval="${BASH_REMATCH[2]}"
        else
            # fallback: show whole line
            params="(unable to parse)"
            retval=""
        fi

        echo "  Parameters: $params"
        if [[ -n "$retval" ]]; then
            interpret_return "$retval"
        else
            echo "  Return value: (unknown)"
        fi
        echo "  ─────────────────────────────────────────────────────"
    done < "$tmpfile"

    rm -f "$tmpfile"
    echo -e "\n${CYAN}─── End of analysis ───${NC}\n"
done
