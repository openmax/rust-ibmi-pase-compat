use std::io::{self, Read, Write};
use std::time::{Duration, Instant};

use mio::{Events, Interest, Poll, Token};
use mio::unix::SourceFd;

fn main() -> io::Result<()> {
    let mut poll = Poll::new()?;
    let mut events = Events::with_capacity(16);

    let fd = 0;
    let mut source = SourceFd(&fd);

    poll.registry().register(
        &mut source,
        Token(0),
        Interest::READABLE,
    )?;

    println!("MIO PASE polling test - q to exit");

    let mut input = io::stdin().lock();
    let mut buf = [0u8; 1];
    let mut count = 0;

    loop {
        let start = Instant::now();

        poll.poll(
            &mut events,
            Some(Duration::from_secs(2)),
        )?;

        if events.is_empty() {
            println!("TIMEOUT {:?}", start.elapsed());
            io::stdout().flush()?;
            continue;
        }

        for event in events.iter() {
            println!("EVENT: {:?}", event);

            if event.token() == Token(0)
                && event.is_readable()
            {
                input.read_exact(&mut buf)?;
                poll.registry().reregister(
                    &mut source,
                    Token(0),
                    Interest::READABLE,
                )?;

                count += 1;

                println!(
                    "KEY #{}: 0x{:02X} - {:?}",
                    count,
                    buf[0],
                    start.elapsed()
                );

                io::stdout().flush()?;

                if buf[0] == b'q' {
                    return Ok(());
                }
            }
        }
    }
}
