use std::io::{self, Read, Write};

fn main() -> io::Result<()> {
    let mut input = io::stdin().lock();
    let mut buf = [0u8; 1];

    println!("Rust stdin keyboard test - q to exit");

    loop {
        input.read_exact(&mut buf)?;

        println!(
            "Received: decimal={} hex=0x{:02X}",
            buf[0], buf[0]
        );

        io::stdout().flush()?;

        if buf[0] == b'q' {
            break;
        }
    }

    Ok(())
}
