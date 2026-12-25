# The programs that run on this machine, and which of them a conversation left. What is read of their
# environments stays in memory and is never printed: they can hold passwords. So can command lines.

has_proc() {
  [ -r /proc/self/environ ]
}

# carriers <entries, a line each>: the pid, a line each, of every program whose environment holds one of
# them. False when the system shows no environment, which is not the same as none that holds one.
carriers() {
  if has_proc; then carriers_in_proc "$1"; else carriers_in_ps "$1"; fi
}

# Linux keeps each entry apart, so one grep reads them all. That of grep itself holds the entry of the
# conversation that asks: found, it proves that environments can be read.
carriers_in_proc() {
  found=$(LC_ALL=C grep -zxlF -e "$1" /proc/self/environ /proc/[0-9]*/environ 2>/dev/null)
  case $found in /proc/self/environ*) ;; *) return 1 ;; esac
  printf '%s\n' "$found" | sed -n 's|^/proc/\([0-9]*\)/environ$|\1|p'
}

# ps elsewhere writes the environment after the arguments, on one line: the arguments, asked alone, are
# taken off the front, so that what a command line says is never read as an environment.
# Entries are apart by spaces only: a value that holds one of them after a space counts as carrying it.
carriers_in_ps() {
  arguments=$(ps -A -ww -o pid=,command= 2>/dev/null) || return
  whole=$(ps -A -E -ww -o pid=,command= 2>/dev/null) || return
  printf '%s\n\n%s\n\n%s\n' "$1" "$arguments" "$whole" | LC_ALL=C awk '
    $0 == "" { part++; next }
    part == 0 { entry[$0] = 1; next }
    { pid = $1; sub(/^ *[0-9]+ /, "") }
    part == 1 { alone[pid] = $0; next }
    (pid in alone) && index($0, alone[pid] " ") == 1 {
      shown = 1
      n = split(substr($0, length(alone[pid]) + 1), word, " ")
      for (i = 1; i <= n; i++) if (word[i] in entry) { print pid; next }
    }
    END { exit !shown }'
}

# left_roots <carriers> <agents>: the pure rule. Reads a line for each program: pid, parent, terminal, age,
# name. A program that carries the entry is left when no live agent is among it and its ancestors; of each
# tree only the highest such one is printed, with its age and name. A tree with a terminal is the person's, and
# one that holds a live agent is in use: neither is listed.
left_roots() {
  LC_ALL=C awk -v carriers="$(printf %s "$1" | tr '\n' ' ')" -v agents="$(printf %s "$2" | tr '\n' ' ')" '
    BEGIN {
      n = split(carriers, one, " "); for (i = 1; i <= n; i++) carries[one[i]] = 1
      n = split(agents, one, " "); for (i = 1; i <= n; i++) agent[one[i]] = 1
    }
    {
      parent[$1] = $2; age[$1] = $4
      if ($3 !~ /^[?-]/) kept[$1] = 1
      pid = $1
      for (i = 1; i <= 4; i++) sub(/^ *[^ ]+/, "")
      gsub(/^ +| +$|[[:cntrl:]]/, "")
      name[pid] = $0
    }
    # The steps are counted: a list read while pids are given again could go round.
    function root_of(p,   root, steps) {
      for (; (p in parent) && steps++ < NR; p = parent[p]) {
        if (p in agent) return ""
        if (p in carries) root = p
      }
      return root
    }
    END {
      for (p in carries) { root = root_of(p); if (root != "") left[root] = 1 }
      for (p in agent) kept[p] = 1
      for (p in kept) { steps = 0; for (q = p; (q in parent) && steps++ < NR; q = parent[q]) delete left[q] }
      for (p in left) printf "%s\t%s\t%s\n", p, age[p], name[p]
    }' | sort -n
}

# folder_of <pid>: where that program works, empty when the system does not say.
folder_of() {
  if has_proc; then
    readlink "/proc/$1/cwd" 2>/dev/null
  else
    lsof -a -p "$1" -d cwd -Fn 2>/dev/null | sed -n 's/^n//p'
  fi
}

# left_programs <entries> <agents>: a line for each program left: pid, age, name, folder. False when the
# system does not let them be told.
left_programs() {
  carried=$(carriers "$1") || return
  table=$(ps -A -o pid=,ppid=,tty=,etime=,ucomm= 2>/dev/null) || return
  printf '%s\n' "$table" | left_roots "$carried" "$2" | while IFS='	' read -r pid age name; do
    folder=$(folder_of "$pid" | tr -d '[:cntrl:]')
    printf '%s\t%s\t%s\t%s\n' "$pid" "$age" "$name" "${folder:-unknown folder}"
  done
}
