fn main() {
    println!("========================================");
    println!(" DT-IDE - IBM i PASE Rust Laboratory");
    println!("========================================");

    println!("OS           : {}", std::env::consts::OS);
    println!("Architecture : {}", std::env::consts::ARCH);
    println!("Family       : {}", std::env::consts::FAMILY);
    println!("Pointer bits : {}", usize::BITS);
    println!("Big endian   : {}", cfg!(target_endian = "big"));
    println!("Little endian: {}", cfg!(target_endian = "little"));
    println!("Process ID   : {}", std::process::id());

    println!("UTF-8 test   : à è é ì ò ù €");
    println!("Unicode test : ┌──────┐");
    println!("               │ Rust │");
    println!("               └──────┘");

    println!("========================================");
}
