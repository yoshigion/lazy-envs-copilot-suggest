pub struct Counter {
    n: u32,
}
impl Counter {
    pub fn new() -> Self {
        Self { n: 0 }
    }
    pub fn bump(&mut self) -> u32 {
        self.n += 1;
        self.n
    }
}
