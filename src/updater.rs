//! Playtube Legacy (2.19): Updates sind ausgebaut – es gibt keine Anfragen an GitHub mehr.
//! Übrig sind nur Hilfen für Start und Autostart: Reste eines früheren Updates aufräumen, auf eine
//! vorige Instanz warten (`--wait-pid`) und erkennen, ob Playtube per Setup installiert ist.

use anyhow::Result;

/// Die Datei, die beim Update getauscht wird: die .exe bzw. unter Linux das AppImage.
fn self_path() -> Result<std::path::PathBuf> {
    #[cfg(not(windows))]
    if let Some(appimage) = std::env::var_os("APPIMAGE") {
        return Ok(appimage.into());
    }
    Ok(std::env::current_exe()?)
}

/// `Playtube.exe` + `.old` -> `Playtube.exe.old`.
fn with_suffix(path: &std::path::Path, suffix: &str) -> std::path::PathBuf {
    let mut name = path.as_os_str().to_owned();
    name.push(suffix);
    name.into()
}

/// Reste eines Updates aufräumen (die alte Datei läuft nach dem Neustart nicht mehr).
pub fn cleanup() {
    if let Ok(current) = self_path() {
        let _ = std::fs::remove_file(with_suffix(&current, ".old"));
        let _ = std::fs::remove_file(with_suffix(&current, ".new"));
    }
}

/// `--wait-pid <pid>` aus den Startargumenten: höchstens 15 s warten, bis der Prozess weg ist.
pub fn wait_for_previous(args: &[String]) {
    let Some(pid) = args.iter().position(|a| a == "--wait-pid").and_then(|i| args.get(i + 1)).and_then(|p| p.parse::<u32>().ok()) else {
        return;
    };
    wait_for_pid(pid);
}

#[cfg(windows)]
fn wait_for_pid(pid: u32) {
    use windows::Win32::Foundation::CloseHandle;
    use windows::Win32::System::Threading::{OpenProcess, WaitForSingleObject, PROCESS_SYNCHRONIZE};
    unsafe {
        if let Ok(handle) = OpenProcess(PROCESS_SYNCHRONIZE, false, pid) {
            WaitForSingleObject(handle, 15_000);
            let _ = CloseHandle(handle);
        }
    }
}

#[cfg(not(windows))]
fn wait_for_pid(pid: u32) {
    let proc = std::path::PathBuf::from(format!("/proc/{pid}"));
    for _ in 0..150 {
        if !proc.exists() {
            return;
        }
        std::thread::sleep(std::time::Duration::from_millis(100));
    }
}

/// Linux: als AppImage gestartet - nur dann kann sich Playtube selbst aktualisieren.
#[cfg(not(windows))]
pub fn is_installed() -> bool {
    std::env::var_os("APPIMAGE").is_some()
}

/// Per Setup installiert (in %LOCALAPPDATA%\Programs) - nur dann kann sich die App selbst
/// aktualisieren.
#[cfg(windows)]
pub fn is_installed() -> bool {
    let local = std::env::var("LOCALAPPDATA").unwrap_or_default().to_lowercase();
    std::env::current_exe()
        .map(|p| p.to_string_lossy().to_lowercase().starts_with(&format!("{local}\\programs")))
        .unwrap_or(false)
}
