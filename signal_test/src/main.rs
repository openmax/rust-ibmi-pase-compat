use std::io;
use signal_hook::consts::signal::{SIGWINCH, SIGINT};
use signal_hook::iterator::Signals;

fn main() -> io::Result<()> {
    let mut signals = Signals::new([SIGWINCH, SIGINT])?;

    println!("PASE signal-hook diagnostic");
    println!("Resize terminal - Ctrl+C to exit");

    for signal in signals.forever() {
        match signal {
            SIGWINCH => println!("SIGWINCH received"),
            SIGINT => {
                println!("SIGINT received");
                break;
            }
            _ => println!("Signal: {}", signal),
        }
    }

    Ok(())
}
