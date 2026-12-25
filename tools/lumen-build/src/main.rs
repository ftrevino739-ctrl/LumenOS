use std::env;
use std::path::Path;
use std::process::{Command, ExitCode};

fn usage() {
    eprintln!("lumen-build 0.1.0");
    eprintln!("Usage:");
    eprintln!("  lumen-build check");
    eprintln!("  lumen-build compose-fedora [output.iso]");
    eprintln!("  lumen-build verify <image.iso>");
}

fn run(program: &str, args: &[&str]) -> Result<(), String> {
    let status = Command::new(program).args(args).status()
        .map_err(|e| format!("could not start {program}: {e}"))?;
    if !status.success() { return Err(format!("{program} exited with {status}")); }
    Ok(())
}

fn check() -> Result<(), String> {
    for tool in ["bash", "curl", "livemedia-creator", "xorriso", "sha256sum"] {
        let found = Command::new("sh")
            .args(["-c", &format!("command -v {tool} >/dev/null 2>&1")])
            .status().map_err(|e| e.to_string())?;
        if !found.success() { return Err(format!("missing required build tool: {tool}")); }
    }
    println!("LumenOS Fedora image build dependencies: OK");
    Ok(())
}

fn main() -> ExitCode {
    let args: Vec<String> = env::args().collect();
    let result: Result<(), String> = match args.get(1).map(String::as_str) {
        Some("check") => check(),
        Some("compose-fedora") => {
            let root = env!("CARGO_MANIFEST_DIR");
            let script = Path::new(root).join("../../scripts/build-iso.sh");
            let mut command = Command::new("bash");
            command.arg(script);
            if let Some(output) = args.get(2) { command.env("OUTPUT_ISO", output); }
            command.status().map_err(|e| format!("failed to run Fedora compose: {e}"))
                .and_then(|s| if s.success() { Ok(()) } else { Err(format!("compose exited with {s}")) })
        }
        Some("verify") if args.len() == 3 => {
            let image = &args[2];
            if !Path::new(image).is_file() { Err(format!("ISO does not exist: {image}")) }
            else {
                run("xorriso", &["-indev", image, "-report_el_torito", "plain"])?;
                run("sha256sum", &[image])
            }
        }
        _ => { usage(); return ExitCode::from(2); }
    };
    match result {
        Ok(()) => ExitCode::SUCCESS,
        Err(error) => { eprintln!("lumen-build: {error}"); ExitCode::FAILURE }
    }
}
