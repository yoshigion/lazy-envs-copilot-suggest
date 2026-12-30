mod util;
fn main() {
    let mut c = util::Counter::new();
    println!("{}", c.bump());
}
