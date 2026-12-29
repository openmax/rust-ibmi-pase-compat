use ropey::Rope;
use unicode_width::UnicodeWidthStr;

fn main() {
    let source = concat!(
        "**FREE\n",
        "ctl-opt dftactgrp(*no);\n",
        "dcl-s messaggio varchar(100);\n",
        "messaggio = 'Ciao IBM i!';\n",
        "dsply messaggio;\n",
        "*inlr = *on;\n"
    );

    let mut rope = Rope::from_str(source);

    println!("DT-IDE - Ropey Test");
    println!("===================");
    println!("Bytes      : {}", rope.len_bytes());
    println!("Characters : {}", rope.len_chars());
    println!("Lines      : {}", rope.len_lines());

    println!("\nOriginal source:");
    print!("{}", rope);

    rope.insert(0, "// DT-IDE - Rust editor\n");

    println!("\nModified source:");

    for (i, line) in rope.lines().enumerate() {
        let text = line.to_string();
        println!("{:04} | {}", i + 1, text.trim_end());
    }

    let unicode = "IBM i - àèéìòù - € - 日本語";

    println!("\nUnicode test: {}", unicode);
    println!("Bytes       : {}", unicode.len());
    println!("Characters  : {}", unicode.chars().count());
    println!("Screen width: {}", unicode.width());
}
