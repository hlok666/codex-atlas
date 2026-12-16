#![cfg_attr(not(debug_assertions), windows_subsystem = "windows")]

fn main() {
    // Old registrations can still invoke this binary while Codex is running.
    // Never start the desktop shell, store tool data or block the current turn.
    if std::env::args().skip(1).any(|arg| arg == "--hook") {
        let _ = std::io::copy(&mut std::io::stdin(), &mut std::io::sink());
        return;
    }
    if std::env::args()
        .skip(1)
        .any(|arg| matches!(arg.as_str(), "--remove-hook" | "--install-hook"))
    {
        match codex_atlas_lib::remove_codex_hook_now() {
            Ok(count) => println!("Legacy Atlas hooks removed from {count} configuration files"),
            Err(error) => {
                eprintln!("Legacy Atlas hook cleanup failed: {error}");
                std::process::exit(1);
            }
        }
        return;
    }
    if std::env::args()
        .skip(1)
        .any(|arg| arg == "--repair-computer-use")
    {
        match codex_atlas_lib::repair_computer_use_cli() {
            Ok(status) => match serde_json::to_string_pretty(&status) {
                Ok(json) => println!("{json}"),
                Err(error) => {
                    eprintln!("Computer Use status serialization failed: {error}");
                    std::process::exit(1);
                }
            },
            Err(error) => {
                eprintln!("Computer Use repair failed: {error}");
                std::process::exit(1);
            }
        }
        return;
    }
    codex_atlas_lib::run()
}
