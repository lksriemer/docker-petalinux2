#!/usr/bin/expect -f
# Auto-accept PetaLinux installer prompts
# Args: <installer> <install_dir>

set timeout -1
set installer   [lindex $argv 0]
set install_dir [lindex $argv 1]
set in_license 0

# Start installer; try positional dir then fall back to "-d"
spawn $installer $install_dir
set timeout 2
expect {
    "ERROR: Invalid options:" { spawn $installer -d $install_dir }
    timeout { }
}

# Tight loop; keep reactions fast
set timeout 2
while {1} {
    expect {
        # --- Directory prompts ---
        -re {(?i)enter.*target.*directory.*sdk.*:} {
            if {$install_dir eq ""} { send "\r" } else { send "$install_dir\r" }
            exp_continue
        }
        -re {(?i)enter.*(install|installation).*directory.*:} {
            if {$install_dir eq ""} { send "\r" } else { send "$install_dir\r" }
            exp_continue
        }

        # --- Enter license screen ---
        -re {(?i)press[[:space:]]+enter[[:space:]]+to[[:space:]]+display[[:space:]]+the[[:space:]]+license} {
            send "\r"
            set in_license 1
            exp_continue
        }

        # --- Pager hints inside license ---
        -re {(?i)--more--|press .* to continue|press q to quit|<q> to quit} {
            send "q"
            exp_continue
        }

        # --- Acceptance prompts ---
        "* >*" {
            set in_license 0
            send "y\r"
            exp_continue
        }
        -re {(?i)accept.*[yY]/?[nN].*[:>]\s*$} {
            set in_license 0
            send "y\r"
            exp_continue
        }
        -re {(?i)\[[yY]/?[nN]\][^:>\n]*[:>]\s*$} {
            set in_license 0
            send "y\r"
            exp_continue
        }
        -re {>\s*$} {
            set in_license 0
            send "y\r"
            exp_continue
        }

        # --- Fallbacks ---
        timeout {
            if {$in_license} { send "q" } else { send "\r" }
            exp_continue
        }
        eof { break }
    }
}
