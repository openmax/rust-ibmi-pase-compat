use std::io::{self, Write};
use std::time::{Duration, Instant};

use crossterm::event::{
    self, Event, KeyCode, KeyModifiers,
};

use crossterm::terminal::{
    enable_raw_mode, disable_raw_mode,
};

struct RawGuard;

impl Drop for RawGuard {
    fn drop(&mut self) {
        let _ = disable_raw_mode();
    }
}

fn main() -> io::Result<()> {
    enable_raw_mode()?;
    let _guard = RawGuard;

    let start = Instant::now();
    let mut count = 0;

    print!("Crossterm event diagnostic\r\n");
    print!("Ctrl+Q to exit\r\n");
    io::stdout().flush()?;

    loop {
        if event::poll(Duration::from_millis(500))? {
            let ev = event::read()?;

            count += 1;

            print!(
                "#{:04} {:10.3} {:?}\r\n",
                count,
                start.elapsed().as_secs_f64(),
                ev
            );

            io::stdout().flush()?;

            if let Event::Key(key) = ev {
                if key.code == KeyCode::Char('q')
                    && key.modifiers.contains(
                        KeyModifiers::CONTROL
                    )
                {
                    break;
                }
            }
        }
    }

    Ok(())
}
