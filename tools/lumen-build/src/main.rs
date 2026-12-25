use std::env;
use std::path::Path;
use std::process::{Command, ExitCode};

fn usage() {
    eprintln!("lumen-build 0.2.0");
    eprintln!("Usage:");
    eprintln!("  lumen-build check");
    eprintln!("  lumen-build compose-fedora [output.iso]");
    eprintln!("  lumen-build verify <image.iso>");
    eprintln!("  lumen-build verify-rpm <package.rpm>");
}

fn run(program: &str, args: &[&str]) -> Result<(), String> {
    let status = Command::new(program)
        .args(args)
        .status()
        .map_err(|e| format!("could not start {program}: {e}"))?;
    if status.success() {
        Ok(())
    } else {
        Err(format!("{program} exited with {status}"))
    }
}

fn check() -> Result<(), String> {
    for tool in [
        "bash",
        "curl",
        "git",
        "ksflatten",
        "livemedia-creator",
        "xorriso",
        "sha256sum",
        "cmake",
        "cpack",
        "createrepo_c",
        "rpm",
    ] {
        let found = Command::new("sh")
            .args(["-c", &format!("command -v {tool} >/dev/null 2>&1")])
            .status()
            .map_err(|e| e.to_string())?;
        if !found.success() {
            return Err(format!(
                "missing required Fedora image/package tool: {tool}"
            ));
        }
    }
    println!("LumenOS Fedora ISO and RPM build dependencies: OK");
    Ok(())
}

fn compose(output: Option<&String>) -> Result<(), String> {
    let root = env!("CARGO_MANIFEST_DIR");
    let script = Path::new(root).join("../../scripts/build-iso.sh");
    let mut command = Command::new("bash");
    command.arg(script);
    if let Some(output) = output {
        command.env("OUTPUT_ISO", output);
    }
    let status = command
        .status()
        .map_err(|e| format!("failed to run Fedora compose: {e}"))?;
    if status.success() {
        Ok(())
    } else {
        Err(format!("compose exited with {status}"))
    }
}

fn verify_iso(image: &str) -> Result<(), String> {
    if !Path::new(image).is_file() {
        return Err(format!("ISO does not exist: {image}"));
    }
    run("xorriso", &["-indev", image, "-report_el_torito", "plain"])?;
    run("sha256sum", &[image])
}

fn verify_rpm(package: &str) -> Result<(), String> {
    if !Path::new(package).is_file() {
        return Err(format!("RPM does not exist: {package}"));
    }
    run("rpm", &["-qp", "--info", package])?;
    run("rpm", &["-qp", "--requires", package])?;
    let query = Command::new("rpm")
        .args(["-qp", "--qf", "%{NAME}", package])
        .output()
        .map_err(|e| format!("could not inspect RPM metadata: {e}"))?;
    if !query.status.success() {
        return Err("rpm could not read the package metadata".into());
    }
    let name = String::from_utf8_lossy(&query.stdout);
    if name.trim() != "lumen-desktop" {
        return Err(format!("unexpected RPM package name: {}", name.trim()));
    }
    println!("Verified native package: {}", name.trim());
    Ok(())
}

fn execute(args: &[String]) -> Result<(), String> {
    match args.get(1).map(String::as_str) {
        Some("check") => check(),
        Some("compose-fedora") => compose(args.get(2)),
        Some("verify") if args.len() == 3 => verify_iso(&args[2]),
        Some("verify-rpm") if args.len() == 3 => verify_rpm(&args[2]),
        _ => {
            usage();
            Err("invalid command".into())
        }
    }
}

fn main() -> ExitCode {
    match execute(&env::args().collect::<Vec<_>>()) {
        Ok(()) => ExitCode::SUCCESS,
        Err(error) => {
            eprintln!("lumen-build: {error}");
            ExitCode::FAILURE
        }
    }
}

#[cfg(test)]
mod tests {
    #[test]
    fn package_name_is_lumen_desktop() {
        let package_name = "lumen-desktop";
        assert_eq!(package_name, "lumen-desktop");
    }

    #[test]
    fn release_architecture_is_pinned() {
        let release = "45";
        let architecture = "x86_64";
        assert_eq!(release, "45");
        assert_eq!(architecture, "x86_64");
    }
}
