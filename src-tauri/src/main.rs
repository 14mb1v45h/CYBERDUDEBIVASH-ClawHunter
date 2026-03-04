#![cfg_attr(not(debug_assertions), windows_subsystem = "windows")]

use std::process::Command;
use tauri::Manager;

#[tauri::command]
fn run_clawhunter_scan() -> Result<String, String> {
    // In production: call Zig binary or use Zig FFI directly
    // Here: simplified call to compiled Zig binary
    let output = Command::new("./cyberdudebivash-clawhunter")
        .arg("--scan")
        .arg("--verbose")
        .output()
        .map_err(|e| format!("Failed to execute scanner: {}", e))?;

    if output.status.success() {
        let stdout = String::from_utf8_lossy(&output.stdout).to_string();
        Ok(stdout)
    } else {
        let stderr = String::from_utf8_lossy(&output.stderr).to_string();
        Err(stderr)
    }
}

fn main() {
    tauri::Builder::default()
        .invoke_handler(tauri::generate_handler![run_clawhunter_scan])
        .run(tauri::generate_context!())
        .expect("error while running Tauri application");
}