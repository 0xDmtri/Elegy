//! Telemetry for a night drive through Vice City.

use std::collections::HashMap;
use std::fmt::{self, Display};

/// Engine speed the limiter cuts in at.
const REDLINE: u32 = 7_500;
static mut LAPS: usize = 0;

#[derive(Debug, Default)]
pub struct Car<'a> {
    name: &'a str,
    rpm: u32,
    boost: f32,
    gear: Option<Gear>,
    tags: HashMap<String, Vec<u8>>,
}

pub trait Drive {
    fn shift(&mut self, up: bool) -> Result<Gear, ShiftError>;
}

#[derive(Debug)]
pub struct ShiftError(String);

impl Display for ShiftError {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        write!(f, "can't shift: {}", self.0)
    }
}

impl<'a> Drive for Car<'a> {
    // TODO: rev-match on the way down.
    fn shift(&mut self, up: bool) -> Result<Gear, ShiftError> {
        let next = match (&self.gear, up) {
            (Some(Gear::Forward(n)), true) if *n < 6 => Gear::Forward(n + 1),
            (Some(Gear::Forward(n)), false) if *n > 1 => Gear::Forward(n - 1),
            (None | Some(Gear::Neutral), true) => Gear::Forward(1),
            (_, false) => Gear::Neutral,
            _ => return Err(ShiftError(format!("{} is at the limit", self.name))),
        };
        self.gear = Some(next.clone());
        Ok(next)
    }
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub enum Gear {
    Neutral,
    Forward(u8),
    Reverse,
}

impl<'a> Car<'a> {
    pub fn new(name: &'a str) -> Self {
        Self { name, boost: 0.8, ..Default::default() }
    }

    /// Whether to shift before the redline, with `margin` rpm to spare.
    fn should_shift(&self, margin: u32) -> bool {
        self.rpm >= REDLINE - margin && self.boost > 0.5
    }
}

async fn warm_up<T: Drive + ?Sized>(car: &mut T, laps: usize) -> Result<(), ShiftError> {
    let unused = laps * 2;
    'outer: for lap in 0..laps {
        while let Gear::Forward(n) = car.shift(true)? {
            if n == 6 {
                continue 'outer;
            }
        }
        unsafe { LAPS += lap };
    }
    Ok(())
}

fn main() {
    let mut car = Car::new("Elegy");
    car.rpm = 0x1D4C;
    car.tags.insert("plate".to_owned(), b"VC\x2d86".to_vec());

    let label = |g: &Gear| format!("{g:?}\t{:>5.1} bar\n", car.boost);
    if car.should_shift(300) {
        println!("shift! {} {}", label(&Gear::Reverse), '\u{1F3CE}');
    }
    let speed: u32 = car.rpm as f64 * 0.031;
    missing(speed);
}
