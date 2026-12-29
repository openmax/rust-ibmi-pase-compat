use std::io::{self, stdout};
use std::time::Duration;

use crossterm::{
    event::{self, Event, KeyCode, KeyEventKind, KeyModifiers},
    execute,
    terminal::{
        enable_raw_mode, disable_raw_mode,
        EnterAlternateScreen, LeaveAlternateScreen,
    },
    cursor::Show,
};

use ratatui::{
    backend::CrosstermBackend,
    layout::{Constraint, Direction, Layout},
    style::{Color, Modifier, Style},
    text::{Line, Span},
    widgets::{Block, Borders, Paragraph},
    Terminal,
};

const SOURCE: &[&str] = &[
    "**free",
    "ctl-opt dftactgrp(*no);",
    "",
    "// DT-IDE - IBM i PASE",
    "// Native Rust laboratory",
    "",
    "dcl-s message varchar(100);",
    "dcl-s counter int(10);",
    "",
    "message = 'Hello IBM i PASE!';",
    "",
    "for counter = 1 to 10;",
    "    dsply message;",
    "endfor;",
    "",
    "// Unicode: àèéìòù €",
    "",
    "*inlr = *on;",
    "return;",
];

struct TerminalGuard;

impl Drop for TerminalGuard {
    fn drop(&mut self) {
        let _ = disable_raw_mode();
        let _ = execute!(
            stdout(),
            LeaveAlternateScreen,
            Show
        );
    }
}

fn main() -> Result<(), Box<dyn std::error::Error>> {
    enable_raw_mode()?;
    let _guard = TerminalGuard;

    execute!(stdout(), EnterAlternateScreen)?;

    let backend = CrosstermBackend::new(stdout());
    let mut terminal = Terminal::new(backend)?;

    let blue = Color::Rgb(0, 0, 128);
    let gray = Color::Rgb(192, 192, 192);

    let mut row: usize = 0;
    let mut col: usize = 0;
    let mut scroll: usize = 0;
    let mut visible: usize = 1;

    let mut message = String::from(
        "Ready - IBM i PASE / Rust / Ratatui"
    );

    loop {
        terminal.draw(|frame| {
            let area = frame.area();

            frame.render_widget(
                Block::default()
                    .style(Style::default().bg(blue)),
                area,
            );

            let sections = Layout::default()
                .direction(Direction::Vertical)
                .constraints([
                    Constraint::Length(1),
                    Constraint::Min(3),
                    Constraint::Length(1),
                    Constraint::Length(3),
                    Constraint::Length(1),
                ])
                .split(area);

            // Main menu
            let menu = Paragraph::new(
                " File  Edit  Search  Compile  Debug  Tools  Help"
            )
            .style(
                Style::default()
                    .fg(Color::Black)
                    .bg(gray)
            );

            frame.render_widget(menu, sections[0]);

            // Source window
            let editor = Block::default()
                .title(" HELLO.rpgle ")
                .borders(Borders::ALL)
                .border_style(
                    Style::default().fg(Color::Cyan)
                )
                .style(Style::default().bg(blue));

            let inner = editor.inner(sections[1]);

            visible = usize::from(inner.height).max(1);

            if row < scroll {
                scroll = row;
            }

            if row >= scroll + visible {
                scroll = row + 1 - visible;
            }

            frame.render_widget(editor, sections[1]);

            let lines: Vec<Line> = SOURCE
                .iter()
                .enumerate()
                .skip(scroll)
                .take(visible)
                .map(|(i, line)| {
                    let color = if line.starts_with("//") {
                        Color::Green
                    } else if line.contains('\'') {
                        Color::Yellow
                    } else {
                        Color::Cyan
                    };

                    let style = if i == row {
                        Style::default()
                            .fg(Color::White)
                            .bg(Color::Rgb(0, 0, 180))
                            .add_modifier(Modifier::BOLD)
                    } else {
                        Style::default().fg(color)
                    };

                    Line::from(vec![
                        Span::styled(
                            format!("{:04} ", i + 1),
                            Style::default().fg(gray),
                        ),
                        Span::styled(*line, style),
                    ])
                })
                .collect();

            frame.render_widget(
                Paragraph::new(lines),
                inner,
            );

            // Cursor position
            let cx = inner.x
                .saturating_add(5)
                .saturating_add(col as u16);

            let cy = inner.y
                .saturating_add((row - scroll) as u16);

            if cx < inner.x.saturating_add(inner.width)
                && cy < inner.y.saturating_add(inner.height)
            {
                frame.set_cursor_position((cx, cy));
            }

            // Status line
            let status = format!(
                " Line {:04}  Col {:03} | UTF-8 | RPGLE | READ ONLY",
                row + 1,
                col + 1
            );

            frame.render_widget(
                Paragraph::new(status)
                    .style(
                        Style::default()
                            .fg(Color::Black)
                            .bg(Color::Cyan)
                    ),
                sections[2],
            );

            // Message window
            frame.render_widget(
                Paragraph::new(message.as_str())
                    .style(
                        Style::default().fg(Color::White)
                    )
                    .block(
                        Block::default()
                            .title(" Messages ")
                            .borders(Borders::ALL)
                            .border_style(
                                Style::default().fg(Color::Cyan)
                            )
                    ),
                sections[3],
            );

            // Function keys
            frame.render_widget(
                Paragraph::new(
                    " F1 Help F2 Save F3 Open F4 Prompt \
                     F5 Run F6 Compile F8 Debug F10 Exit"
                )
                .style(
                    Style::default()
                        .fg(Color::Black)
                        .bg(gray)
                ),
                sections[4],
            );
        })?;

        if !event::poll(Duration::from_millis(250))? {
            continue;
        }

        match event::read()? {
            Event::Resize(w, h) => {
                message = format!(
                    "Terminal resized: {} x {}", w, h
                );
            }

            Event::Key(key) => {
                if key.kind == KeyEventKind::Release {
                    continue;
                }

                match key.code {
                    KeyCode::Esc | KeyCode::F(10) => break,

                    KeyCode::Char('c')
                        if key.modifiers.contains(
                            KeyModifiers::CONTROL
                        ) => break,

                    KeyCode::Up => {
                        row = row.saturating_sub(1);
                    }

                    KeyCode::Down => {
                        row = (row + 1).min(SOURCE.len() - 1);
                    }

                    KeyCode::Left => {
                        col = col.saturating_sub(1);
                    }

                    KeyCode::Right => {
                        col = (col + 1)
                            .min(SOURCE[row].chars().count());
                    }

                    KeyCode::Home => col = 0,

                    KeyCode::End => {
                        col = SOURCE[row].chars().count();
                    }

                    KeyCode::PageUp => {
                        row = row.saturating_sub(visible);
                    }

                    KeyCode::PageDown => {
                        row = (row + visible)
                            .min(SOURCE.len() - 1);
                    }

                    KeyCode::F(n) => {
                        message = format!(
                            "Function F{} pressed - prototype", n
                        );
                    }

                    _ => {
                        message = format!("Key: {:?}", key);
                    }
                }

                col = col.min(SOURCE[row].chars().count());
            }

            _ => {}
        }
    }

    terminal.show_cursor()?;

    Ok(())
}
