unsafe extern "C" {
    fn total_of_the_cart() -> i32;
}

fn main() {
    println!("{}", unsafe { total_of_the_cart() });
}
